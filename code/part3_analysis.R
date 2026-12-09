# Summarise species richness and bootstrap half-life intervals for each nu.
# Run from the repository root: source("code/part3_analysis.R")

source("code/part2_functions.R")
source("code/part3_functions.R")

file_patterns <- c(
  "0.002" = "^part3_output_[0-9]+\\.rda$",
  "0.005" = "^part3_round2_nu0\\.005_[0-9]+\\.rda$",
  "0.01"  = "^part3_round2_nu0\\.01_[0-9]+\\.rda$"
)

tables <- list()
mean_curves <- list()

for (nu in names(file_patterns)) {
  pattern <- file_patterns[[nu]]
  files <- list.files("data", pattern = pattern)

  # Skip this nu if its output files have not been downloaded yet.
  if (length(files) == 0) {
    cat("No files found for nu =", nu, "- skipping.\n")
    next
  }

  runs <- summarise_runs(pattern, data_dir = "data")
  curves <- summarise_curves(runs)

  # Give each nu a fixed seed so its CI is independent of the loop order.
  set.seed(round(100000 * as.numeric(nu)))
  boot <- bootstrap_t_half(runs, n_boot = 1000)

  # Both functions return fractions in the order stored in runs$params.
  tab <- curves$table
  tab$lower <- boot$ci$lower
  tab$upper <- boot$ci$upper
  tab$n_na <- boot$ci$n_na
  tab$nu <- as.numeric(nu)
  tab$n <- runs$n

  # Use the last 100 generations in both rounds to exclude the early decline
  # and compare the same window across all nu values.
  last_cols <- tail(seq_len(ncol(curves$mean_curves)), 100)
  tab$late_mean <- rowMeans(curves$mean_curves[, last_cols, drop = FALSE])
  tab$late_minus_s_new <- tab$late_mean - tab$s_new

  tables[[nu]] <- tab
  mean_curves[[nu]] <- curves$mean_curves
}

if (length(tables) == 0) {
  stop("No matching Part 3 output files were found in data/.")
}

summary_table <- do.call(rbind, tables)
rownames(summary_table) <- NULL
print(summary_table, row.names = FALSE)

save(summary_table, mean_curves, file = "data/part3_summary.rda")
