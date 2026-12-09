# Part 3: habitat loss simulations for the HPC
# Runs locally (from the repository root) or as a cluster array job.

rm(list = ls())
graphics.off()

## ---- where are we running? ----
iter <- as.numeric(Sys.getenv("PBS_ARRAY_INDEX"))
on_cluster <- !is.na(iter)
if (!on_cluster) iter <- 1

if (on_cluster) {
  source("/rds/general/user/zq725/home/part2_functions.R")
  source("/rds/general/user/zq725/home/part3_functions.R")
  output_dir <- ""
} else {
  source("code/part2_functions.R")
  source("code/part3_functions.R")
  output_dir <- "data/"
}


## ---- parameters ----
J <- 5000
speciation_rate <- as.numeric(Sys.getenv("NU", "0.005"))
fractions <- c(0.1, 0.3, 0.5, 0.7, 0.9)
burn_in <- as.numeric(Sys.getenv("BURN_IN", "1500"))
n_after <- 500
n_sample <- 500
n_reps <- 8

set.seed(iter + 100000 * speciation_rate)

nu_label <- format(speciation_rate, scientific = FALSE, trim = TRUE)

if (on_cluster) {
  filename <- paste0(output_dir, "part3_round2_nu", nu_label, "_", iter, ".rda")
} else {
  dir.create(output_dir, showWarnings = FALSE, recursive = TRUE)
  filename <- paste0(output_dir, "part3_round2_nu", nu_label, "_local_test.rda")
}

## ---- simulations ----
results <- vector("list", n_reps)
for (rep_id in seq_len(n_reps)) {
  habitat_result <- run_replicate(J, speciation_rate, fractions, burn_in, n_after)
  reference <- vector("list", length(fractions))
  names(reference) <- as.character(fractions)

  for (i in seq_along(fractions)) {
    J_prime <- remaining_size(J, fractions[i])
    reference[[i]] <- reference_richness(J_prime, speciation_rate, burn_in, n_sample)
  }

  results[[rep_id]] <- list(habitat_loss = habitat_result, reference = reference)

    local({
    results <- results[seq_len(rep_id)]
    tmp_file <- paste0(filename, ".tmp")

    save(results, J, speciation_rate, fractions, burn_in, n_after, n_sample,
         n_reps, iter, file = tmp_file)

    stopifnot(file.rename(tmp_file, filename))
  })
}
