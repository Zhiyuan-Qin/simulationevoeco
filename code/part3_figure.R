# Plot the Part 3 results from the saved summary.
# Run from the repository root: source("code/part3_figure.R")

rm(list = ls())
load("data/part3_summary.rda")

## ---- colours and labels ----
loss_cols <- c("#84b9f3", "#519ced", "#257de0", "#1b64be", "#0f4a96")
nu_cols <- c("#f59255", "#d45d1c", "#8f3a0c")
nu_values <- c(0.002, 0.005, 0.01)
nu_labels <- expression(nu == 0.002, nu == 0.005, nu == 0.01)
nu_pch <- c(16, 17, 15)
offsets <- c(-0.015, 0, 0.015)

fractions <- sort(unique(summary_table$fraction))
loss_labels <- paste0(round(100 * fractions), "%")

# Use the same fraction order for the curves, colours and equilibrium levels.
curves_a <- mean_curves[["0.002"]][as.character(fractions), , drop = FALSE]
table_a <- summary_table[summary_table$nu == 0.002, ]
s_new_a <- table_a$s_new[match(fractions, table_a$fraction)]

# Show 150 generations, about four times the largest upper CI of 36 generations.
generations <- 0:150
early_curves <- curves_a[, generations + 1, drop = FALSE]

total_loss <- summary_table$extinction_debt + summary_table$immediate_extinction
summary_table$delayed_fraction <- ifelse(
  total_loss == 0, NA_real_, summary_table$extinction_debt / total_loss
)

nu_legend <- function() {
  legend(
    "bottom", inset = c(0, 1.01), xpd = NA, horiz = TRUE, bty = "n",
    legend = nu_labels, col = nu_cols, pch = nu_pch, lty = 1,
    seg.len = 1, x.intersp = 0.5, cex = 1
  )
}

## ---- PDF layout ----
dir.create("results", showWarnings = FALSE)
pdf("results/part3_figure.pdf", width = 7, height = 5.5, pointsize = 9)

# Give the five richness curves a full-width panel.
# Place b and c side by side so their habitat-loss axes can be compared.
layout(matrix(c(1, 1, 2, 3), nrow = 2, byrow = TRUE))
par(mar = c(3.5, 4, 5, 0.8), mgp = c(2.2, 0.65, 0), las = 1, cex = 1)

## ---- panel a ----
matplot(
  generations, t(early_curves), type = "l",
  col = loss_cols, lty = 1, lwd = 1.5,
  ylim = range(early_curves, s_new_a, finite = TRUE),
  xlab = "Generations after habitat loss", ylab = "Mean species richness"
)

for (i in seq_along(fractions)) {
  abline(h = s_new_a[i], col = loss_cols[i], lty = 2)
}

title(main = expression("Richness after habitat loss (" * nu * " = 0.002)"),
      line = 3.5, font.main = 1)
legend(
  "bottom", inset = c(0, 1.01), xpd = NA, ncol = 3, bty = "n",
  legend = c(paste(loss_labels, "loss"), "New equilibrium"),
  col = c(loss_cols, "grey30"), lty = c(rep(1, 5), 2), lwd = 1.5
)
mtext("a", side = 3, line = 1.5, adj = 0, font = 2, cex = 1.5)

## ---- panel b ----
par(mar = c(3.5, 4, 3.7, 0.8))
x_limits <- range(fractions) + c(-0.03, 0.03)
y_limits <- range(0, summary_table$t_half, summary_table$upper, na.rm = TRUE)

plot(
  x_limits, y_limits, type = "n", xaxt = "n",
  xlab = "Habitat loss", ylab = "Half-life (generations)"
)
axis(1, at = fractions, labels = loss_labels)

for (i in seq_along(nu_values)) {
  tab <- summary_table[summary_table$nu == nu_values[i], ]
  tab <- tab[order(tab$fraction), ]

  # Offset each nu slightly so the confidence intervals can be distinguished.
  x <- tab$fraction + offsets[i]
  valid <- is.finite(tab$lower) & is.finite(tab$upper)
  wide <- valid & tab$upper > tab$lower
  flat <- valid & tab$upper == tab$lower

  arrows(
    x[wide], tab$lower[wide], x[wide], tab$upper[wide],
    angle = 90, code = 3, length = 0.02, col = nu_cols[i]
  )

  # An interval with equal limits is shown as a single horizontal cap.
  segments(
    x[flat] - 0.005, tab$lower[flat],
    x[flat] + 0.005, tab$upper[flat], col = nu_cols[i]
  )

  lines(x, tab$t_half, type = "b", col = nu_cols[i], pch = nu_pch[i])
}

title(main = expression("Half-life by " * nu), line = 2.2, font.main = 1)
nu_legend()
mtext("b", side = 3, line = 1.5, adj = 0, font = 2, cex = 1.5)

## ---- panel c ----
plot(
  x_limits, c(0, 1), type = "n", xaxt = "n",
  xlab = "Habitat loss", ylab = "Delayed fraction of total loss"
)
axis(1, at = fractions, labels = loss_labels)
abline(h = 0.5, lty = 2, col = "grey45")
text(0.15, 0.45, "Half of total loss delayed",
     pos = 4, col = "grey35", cex = 0.9)

for (i in seq_along(nu_values)) {
  tab <- summary_table[summary_table$nu == nu_values[i], ]
  tab <- tab[order(tab$fraction), ]

  lines(tab$fraction, tab$delayed_fraction, type = "b",
        col = nu_cols[i], pch = nu_pch[i])
}

title(main = "Delayed share of species loss", line = 2.2, font.main = 1)
nu_legend()
mtext("c", side = 3, line = 1.5, adj = 0, font = 2, cex = 1.5)

dev.off()
