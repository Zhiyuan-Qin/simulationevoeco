remaining_size <- function(J, fraction) {
  # To avoid missing individuals due to floating-point errors
  round(J * (1 - fraction))
}

habitat_loss <- function(community, fraction) {
  # Simulate habitat loss by randomly removing a fraction of individuals from the community
  if (fraction < 0 || fraction > 1) {
    stop("Fraction must be between 0 and 1.")
  }
  size <- length(community)
  n_keep <- remaining_size(size, fraction)
  if (n_keep < 1) {
    stop("Fraction too large, would remove all individuals.")
  }
  keep_indices <- sample(1:size, size = n_keep, replace = FALSE)
  new_community <- community[keep_indices]
  return(new_community)
}

run_replicate <- function(J, speciation_rate, fractions, burn_in, n_after) {
  # use maximum richness as a consistent starting point.
  community <- init_community_max(J)
  for (g in seq_len(burn_in)) {
    community <- neutral_generation(community, speciation_rate)
  }
  richness_before <- species_richness(community)
  richness_after <- matrix(
    nrow = length(fractions),
    ncol = n_after + 1L,
    dimnames = list(as.character(fractions), as.character(0:n_after))
  )
  for (i in seq_along(fractions)) {
    # Each fraction is applied to the same community after burn-in.
    reduced_community <- habitat_loss(community, fractions[i])
    if (n_after > 0L && length(reduced_community) < 2L) {
      stop("At least two individuals must remain to simulate more generations.")
    }
    richness_after[i, ] <- richness_time_series(
      reduced_community, speciation_rate, n_after
    )
  }
  list(
    richness_before = richness_before,
    richness_after = richness_after
  )
}

reference_richness <- function(J_prime, speciation_rate, burn_in, n_sample) {
  # Simulate a reference richness time series for a given community size and speciation rate
  community <- init_community_max(J_prime)
  for (g in seq_len(burn_in)) {
    community <- neutral_generation(community, speciation_rate)
  }
  return(richness_time_series(community, speciation_rate, n_sample))
}

half_life <- function(curve, s_new) {
  threshold <- s_new + (curve[1] - s_new) / 2
  crossed <- which(curve <= threshold)

  # Return NA (rather than stopping with an error) if the curve never reaches
  # the threshold, so that one loss fraction does not stop the whole analysis.
  if (length(crossed) == 0L) {
    return(NA_integer_)
  }

  return(crossed[1] - 1L)
}

summarise_runs <- function(file_pattern, data_dir = "data") {
  files <- list.files(data_dir, pattern = file_pattern, full.names = TRUE)

  if (length(files) == 0) {
    stop("No files matched '", file_pattern, "' in ", data_dir)
  }

  params <- NULL
  parameter_names <- c("J", "speciation_rate", "fractions", "burn_in",
                       "n_after", "n_sample")
  run_curves <- list()
  s_old <- numeric()
  reference_means <- list()
  n <- 0L

  for (file in files) {
    job <- new.env()
    load(file, envir = job)
    current_params <- mget(parameter_names, envir = job, inherits = FALSE)

    if (is.null(params)) {
      params <- current_params
    } else if (!identical(current_params, params)) {
      stop("Parameters differ from the first file: ", file)
    }

    # Use the replicates actually saved, including those from partial jobs.
    for (replicate_result in job$results) {
      n <- n + 1L
      loss <- replicate_result$habitat_loss

      run_curves[[n]] <- loss$richness_after
      s_old[n] <- loss$richness_before
      reference_means[[n]] <- vapply(replicate_result$reference, mean, numeric(1))
    }
  }

  if (n == 0L) {
    stop("The matched files contain no saved replicates.")
  }

  # One matrix per loss fraction: rows are replicates, columns are generations.
  # Bootstrap can sample the same rows across fractions and then use colMeans().
  curves <- vector("list", length(params$fractions))
  names(curves) <- as.character(params$fractions)

  for (i in seq_along(curves)) {
    rows <- lapply(run_curves, function(run) run[i, ])
    curves[[i]] <- do.call(rbind, rows)
  }

  # Rows match the replicate order in curves and s_old.
  s_new <- do.call(rbind, reference_means)
  colnames(s_new) <- names(curves)

  return(list(curves = curves, s_old = s_old, s_new = s_new,
              n = n, params = params))
}

summarise_curves <- function(runs, rows = seq_len(runs$n)) {
  fractions <- runs$params$fractions

  # Use the same replicate rows for every fraction and its reference simulation.
  curves <- lapply(runs$curves, function(curve) {
    colMeans(curve[rows, , drop = FALSE])
  })
  mean_curves <- do.call(rbind, curves)

  s_new <- colMeans(runs$s_new[rows, , drop = FALSE])
  s_old <- mean(runs$s_old[rows])
  s0 <- mean_curves[, 1]

  t_half <- sapply(seq_along(fractions), function(i) {
    half_life(mean_curves[i, ], s_new[i])
  })

  summary_table <- data.frame(
    fraction = fractions,
    J_prime = remaining_size(runs$params$J, fractions),
    s_old = s_old,
    s0 = s0,
    immediate_extinction = s_old - s0,
    s_new = s_new,
    extinction_debt = s0 - s_new,
    t_half = t_half,
    row.names = NULL
  )
  # Panel a requires an average curve, while bootstrap only requires a table
  return(list(mean_curves = mean_curves, table = summary_table))
}

bootstrap_t_half <- function(runs, n_boot = 1000) {
  fractions <- runs$params$fractions
  boot_values <- matrix(NA_integer_, nrow = n_boot, ncol = length(fractions))
  colnames(boot_values) <- as.character(fractions)

  # Set the seed in the analysis script so the full analysis can be reproduced.
  for (b in seq_len(n_boot)) {
    rows <- sample(runs$n, runs$n, replace = TRUE)
    result <- summarise_curves(runs, rows = rows)
    boot_values[b, ] <- result$table$t_half
  }

  # NA means the threshold was not reached during the simulation.
  # Compute limits among runs that reached it and report how many were excluded.
  n_na <- colSums(is.na(boot_values))
  lower <- rep(NA_real_, length(fractions))
  upper <- rep(NA_real_, length(fractions))

  for (i in seq_along(fractions)) {
    if (n_na[i] < n_boot) {
      limits <- quantile(boot_values[, i], probs = c(0.025, 0.975),
                         na.rm = TRUE, type = 1)
      lower[i] <- limits[1]
      upper[i] <- limits[2]
    }
  }

  ci <- data.frame(fraction = fractions, lower = lower, upper = upper,
                   n_na = n_na, row.names = NULL)

  return(list(ci = ci, boot_values = boot_values))
}
