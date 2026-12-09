# Summarise species richness and half-life after habitat loss.
# Run from the repository root: source("code/part3_analysis.R")

source("code/part2_functions.R")
source("code/part3_functions.R")

file_pattern <- "^part3_output_.*\\.rda$"
files <- list.files("data", pattern = file_pattern, full.names = TRUE)
cat("Files found:", length(files), "\n")
stopifnot(length(files) > 0)

# Read the results from all files and combine them to calculate mean richness curves and half-lives.
before <- numeric()
n <- 0
first_params <- NULL

for (file in files) {
  load(file)

    current_params <- list(
    J = J,
    speciation_rate = speciation_rate,
    fractions = fractions,
    burn_in = burn_in,
    n_after = n_after,
    n_sample = n_sample
  )

  if (is.null(first_params)) {
    first_params <- current_params
    sum_matrix <- matrix(0, nrow = length(fractions), ncol = n_after + 1)
    sum_ref <- numeric(length(fractions))
  } else {
    stopifnot(identical(current_params, first_params))
  }

  for (replicate_result in results) {
    before <- c(before, replicate_result$habitat_loss$richness_before)
    sum_matrix <- sum_matrix + replicate_result$habitat_loss$richness_after
    sum_ref <- sum_ref + sapply(replicate_result$reference, mean)
    n <- n + 1
  }
}

# Calculate mean richness and half-life for each loss fraction
mean_curves <- sum_matrix / n
s_new <- sum_ref / n
s_old <- mean(before)
s0 <- mean_curves[, 1]

t_half <- sapply(seq_along(fractions), function(i) {
  half_life(mean_curves[i, ], s_new[i])
})

# Compare the last 500 generations with the reference mean
stopifnot(n_after >= 500)
last_500_cols <- (n_after - 498):(n_after + 1)
last_500_mean <- rowMeans(mean_curves[, last_500_cols, drop = FALSE])
print(data.frame(fraction = fractions, s_new, last_500_mean), row.names = FALSE)

# Print and save the round 1 summary
summary_table <- data.frame(
  fraction = fractions,
  J_prime = remaining_size(J, fractions),
  s_old = s_old,
  s0 = s0,
  immediate_extinction = s_old - s0,
  s_new = s_new,
  extinction_debt = s0 - s_new,
  t_half = t_half,
  last_500_mean = last_500_mean
)

print(summary_table, row.names = FALSE)
save(mean_curves, summary_table, n, J, speciation_rate, fractions, n_after,
     file = "data/part3_round1_summary.rda")
