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
