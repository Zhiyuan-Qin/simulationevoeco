# Draw the conceptual diagram for the Part 3 model, responses and workflow.
# Run from the repository root: source("code/part3_conceptual_diagram.R")

rm(list = ls())

# Figure number of the Part 3 results figure in the report.
results_figure_label <- "Figure 4"

pdf("results/part3_conceptual_diagram.pdf", width = 7, height = 4.2, pointsize = 9)
par(mar = c(0, 0, 0, 0), xaxs = "i", yaxs = "i")
plot.new()
plot.window(xlim = c(0, 100), ylim = c(0, 100))

# Blue marks model stages, orange marks HPC runs, grey marks other workflow steps.
# Rust marks the two responses measured in panel b.
model_fill <- "#dcecfb"
model_border <- "#257de0"
hpc_fill <- "#fbe3d3"
hpc_border <- "#d45d1c"
response_col <- "#8f3a0c"

# Each element of labels is one line (a string or an expression).
# Lines are spaced evenly around the box centre; the first line is bold.
draw_box <- function(left, right, bottom, top, labels,
                     fill = "grey96", border = "grey55", lty = 1,
                     line_gap = 4.2) {
  rect(left, bottom, right, top, col = fill, border = border, lwd = 1.2, lty = lty)
  n <- length(labels)
  y <- (bottom + top) / 2 + line_gap * ((n - 1) / 2 - (seq_len(n) - 1))
  for (i in seq_len(n)) {
    text((left + right) / 2, y[i], labels[[i]], font = if (i == 1) 2 else 1)
  }
}

## ---- panel a: model ----
text(2, 95, "a", adj = 0, font = 2, cex = 1.4)
text(5, 95, "Model", adj = 0, cex = 1.2)

draw_box(2, 19, 64, 86,
         list("Burn-in", expression(J == 5000), expression("speciation rate" ~ nu)),
         fill = model_fill, border = model_border)
draw_box(22, 38, 64, 86,
         list("Habitat loss", "f = 10-90%", expression(J * minute == (1 - f) * J)),
         fill = model_fill, border = model_border)
draw_box(41, 58, 64, 86,
         list("Relaxation", "continue neutral", expression("dynamics at" ~ J * minute)),
         fill = model_fill, border = model_border)
arrows(19, 75, 22, 75, length = 0.06)
arrows(38, 75, 41, 75, length = 0.06)

# The reference run gives the new equilibrium that the relaxation approaches.
draw_box(41, 58, 49, 58,
         list("Reference run", expression("at" ~ J * minute %->% S[new])),
         fill = "white", border = model_border, lty = 2)
arrows(49.5, 58, 49.5, 64, length = 0.05, lty = 2, col = model_border)

## ---- panel b: schematic richness curve ----
text(62, 95, "b", adj = 0, font = 2, cex = 1.4)
text(65, 95, "Responses", adj = 0, cex = 1.2)
text(98, 95, "schematic", adj = 1, font = 3, col = "grey40", cex = 0.85)

x_zero <- 74
s_old <- 84
s0 <- 76
s_new <- 60
half_time <- 5

arrows(66, 52, 98, 52, length = 0.06)
arrows(66, 52, 66, 90, length = 0.06)
text(64, 71, expression(S(t)), srt = 90)
text(98, 48.5, "Generations", adj = 1)
text(x_zero, 48.5, "0")

# Both responses are vertical distances, drawn in the same colour.
segments(66.5, s_old, x_zero, s_old, lwd = 1.6)
segments(x_zero, s_old, x_zero, s0, lwd = 1.6, col = response_col)
text(x_zero + 1.5, (s_old + s0) / 2, "Immediate extinction", adj = 0, col = response_col)
segments(x_zero, s_new, 98, s_new, lty = 2, col = "grey45")

time <- seq(0, 23, length.out = 150)
richness <- s_new + (s0 - s_new) * 2^(-time / half_time)
lines(x_zero + time, richness, col = model_border, lwd = 1.8)

text(70, 87.5, expression(S[old]))
text(x_zero - 1, s0, expression(S(0)), adj = 1)
text(97, s_new - 3, expression(S[new]), adj = 1)

# Mark the generation when half of the extinction debt remains.
s_half <- s_new + (s0 - s_new) / 2
segments(x_zero + half_time, 52, x_zero + half_time, s_half, lty = 3, col = "grey45")
points(x_zero + half_time, s_half, pch = 16, cex = 0.7, col = model_border)
text(x_zero + half_time, 48.5, expression(t[1/2]))

# The bracket spans the vertical difference from S(0) to S_new.
segments(96, s_new, 96, s0, col = response_col)
segments(95.4, c(s_new, s0), 96.6, c(s_new, s0), col = response_col)
text(94.5, 69, "Extinction\ndebt", adj = 1, col = response_col)

## ---- panel c: workflow ----
segments(2, 44, 98, 44, col = "grey80")
text(2, 39, "c", adj = 0, font = 2, cex = 1.4)
text(5, 39, "Workflow", adj = 0, cex = 1.2)

left  <- c(2, 12.5, 30, 51.5, 71, 85.5)
right <- c(10, 27.5, 49, 68.5, 83, 96.5)
bottom <- 8
top <- 32

draw_box(left[1], right[1], bottom, top, list("Local", "tests"))
draw_box(left[2], right[2], bottom, top,
         list("Round 1 HPC", expression(nu == 0.002),
              expression(40 ~ "jobs" %*% 12 ~ "reps"), "144 reps kept"),
         fill = hpc_fill, border = hpc_border)
draw_box(left[3], right[3], bottom, top,
         list("Lessons", "28 jobs timed out", "save each replicate",
              expression(t[1/2] ~ "hump: vary" ~ nu)))
draw_box(left[4], right[4], bottom, top,
         list("Round 2 HPC", expression(nu == "0.005, 0.01"),
              expression(2 %*% 25 ~ "jobs" %*% 8 ~ "reps"), "400 reps"),
         fill = hpc_fill, border = hpc_border)
draw_box(left[5], right[5], bottom, top, list("Summarise", "+ bootstrap", "95% CI"))
draw_box(left[6], right[6], bottom, top, list(results_figure_label, "answer"))

mid_y <- (bottom + top) / 2
arrows(right[1:5], mid_y, left[2:6], mid_y, length = 0.06)

dev.off()
