# Figure for part 2
# Run from the repository root: source("code/part2_figure.R")

rm(list = ls())
source("code/part2_functions.R")

# Parameters for the neutral model
community_size  <- 100   # J
speciation_rate <- 0.1   # nu
n_generations   <- 200   # T, length of the time series in panel a
seed            <- 1
burn_in   <- 200  # generations before collecting octaves (increase for much larger J)
n_samples <- 100  # number of octave readings averaged for panel b
interval  <- 2    # generations between readings
if (community_size < 2) {
  stop("Community size must be at least 2 for the neutral model.")
}
if (speciation_rate < 0 || speciation_rate > 1) {
  stop("Speciation rate must be between 0 and 1.")
}
if (n_generations < 1) {
  stop("Number of generations must be at least 1.")
}
if (burn_in < 0) {
  stop("Burn-in generations must be non-negative.")
}
if (n_samples < 1) {
  stop("Number of samples must be at least 1.")
}
if (interval < 1) {
  stop("Interval between samples must be at least 1.")
}

## ---- simulations ----
set.seed(seed)
richness_max <- richness_time_series(init_community_max(community_size), speciation_rate, n_generations)
richness_min <- richness_time_series(init_community_min(community_size), speciation_rate, n_generations)
generations <- 0:n_generations
octaves_max <- mean_octaves(init_community_max(community_size), speciation_rate, burn_in, n_samples, interval)
octaves_min <- mean_octaves(init_community_min(community_size), speciation_rate, burn_in, n_samples, interval)
n_oct <- max(length(octaves_max), length(octaves_min))
oct_max <- c(octaves_max, rep(0, n_oct - length(octaves_max)))
oct_min <- c(octaves_min, rep(0, n_oct - length(octaves_min)))
n <- 1:n_oct
labels <- 2^(n - 1)
pdf("results/part2_figure.pdf", width = 7, height = 3.5, pointsize = 9)
par(mfrow = c(1, 2))

## ---- panel a ----
red_line  <- adjustcolor("red",  alpha.f = 0.7)
blue_line <- adjustcolor("blue", alpha.f = 0.7)
plot(generations, richness_max, type = "l", col = red_line, ylim = c(0, community_size * 1.3), 
     xlab = "Generation", ylab = "Species richness", las = 1,
     main = "Species richness over time")
lines(generations, richness_min, col = blue_line)
legend("topright", legend = c("Maximum initial richness", "Minimum initial richness"), col = c(red_line, blue_line), lty = 1, bty = "n")
mtext("a", side = 3, line = 1.5, adj = -0.12, font = 2, cex = 1.5)

## ---- panel b ----
barplot(rbind(oct_max, oct_min), beside = TRUE,
        col = c(red_line, blue_line), names.arg = labels, las = 1,
        xlab = "Abundance octave (lower bound)",
        ylab = "Mean number of species",
        cex.names = 0.8, ylim = c(0, max(oct_max, oct_min) * 1.4),
        main = "Species abundance distribution")
legend("topright", legend = c("Maximum initial richness", "Minimum initial richness"), fill = c(red_line, blue_line), bty = "n")
mtext("b", side = 3, line = 1.5, adj = -0.12, font = 2, cex = 1.5)

dev.off()
