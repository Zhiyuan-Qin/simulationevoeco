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

set.seed(iter)

## ---- parameters ----
J <- 5000
speciation_rate <- 0.002
fractions <- c(0.1, 0.3, 0.5, 0.7, 0.9)
burn_in <- 2400
n_after <- 1000
n_sample <- 1000
n_reps <- 12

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
}

## ---- save ----
if (on_cluster) {
  filename <- paste0(output_dir, "part3_output_", iter, ".rda")
} else {
  dir.create(output_dir, showWarnings = FALSE, recursive = TRUE)
  filename <- paste0(output_dir, "part3_local_test.rda")
}
save(results, J, speciation_rate, fractions, burn_in, n_after, n_sample,
     n_reps, iter, file = filename)
