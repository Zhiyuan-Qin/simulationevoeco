# Tests for the functions in part3_functions.R
# Run from the repository root: source("code/test_part3.R")

source("code/part2_functions.R")
source("code/part3_functions.R")

# Test habitat_loss function
community <- c(1, 1, 2, 3, 3, 3, 4, 5)
new_community <- habitat_loss(community, fraction = 0.5)
stopifnot(length(new_community) == 4) # size should decrease by the correct amount
stopifnot(all(new_community %in% community)) # all remaining individuals should be from the original
new_community_0 <- habitat_loss(community, fraction = 0)
stopifnot(identical(sort(new_community_0), sort(community))) # no change when fraction is 0
stopifnot(inherits(try(habitat_loss(community, -0.1), silent = TRUE), "try-error"))
stopifnot(inherits(try(habitat_loss(community, 1), silent = TRUE), "try-error"))
stopifnot(all(replicate(100, length(unique(habitat_loss(1:10, 0.5))) == 5)))

# Test run_replicate function
fractions <- c(0, 0.25, 0.6)
set.seed(1)
result <- run_replicate(20, 0.1, fractions, 5, 3)
richness <- result$richness_after
stopifnot(all(dim(richness) == c(length(fractions), 3 + 1)))
stopifnot(all(richness[, 1] <= result$richness_before))
stopifnot(all(richness[, 1] <= c(20, 15, 8)))
stopifnot(richness[1, 1] == result$richness_before)
set.seed(1)
stopifnot(identical(result, run_replicate(20, 0.1, fractions, 5, 3)))
no_speciation <- run_replicate(20, 0, fractions, 5, 3)
stopifnot(all(apply(no_speciation$richness_after, 1, function(row) {
  all(diff(row) <= 0)
})))

# Test reference_richness function
J_prime <- 10
n_sample <- 3
set.seed(1)
reference <- reference_richness(J_prime, 0.1, 5, n_sample)
stopifnot(is.numeric(reference), length(reference) == n_sample + 1)
stopifnot(all(reference <= J_prime))
set.seed(1)
reference_again <- reference_richness(J_prime, 0.1, 5, n_sample)
stopifnot(identical(reference, reference_again))
set.seed(1)
no_speciation <- reference_richness(J_prime, 0, 200, n_sample)
stopifnot(all(no_speciation == 1))

# Test remaining_size()
stopifnot(remaining_size(5000, 0.3) == 3500)
stopifnot(remaining_size(8, 0.5) == 4)

# Check that habitat_loss() keeps the expected number of individuals
for (f in c(0, 0.3, 0.5, 0.62)) {
  stopifnot(length(habitat_loss(1:20, f)) == remaining_size(20, f))
}

# Test half_life function
curve <- c(100, 80, 60, 40, 30, 20)
stopifnot(half_life(curve, s_new = 20) == 2)
stopifnot(half_life(c(20, 20, 20), s_new = 20) == 0)
stopifnot(identical(half_life(c(100, 80, 70), s_new = 20), NA_integer_))

# Test summarise_runs function
make_replicate <- function(curve) {
  list(
    habitat_loss = list(
      richness_before = 15,
      richness_after = matrix(curve, nrow = 1)
    ),
    reference = list("0.5" = c(7, 9))
  )
}
write_fake_file <- function(path, curves, speciation_rate = 0.002) {
  J <- 4
  fractions <- 0.5
  burn_in <- 1
  n_after <- 2
  n_sample <- 1
  results <- lapply(curves, make_replicate)
  save(results, J, speciation_rate, fractions, burn_in, n_after, n_sample,
       file = path)
}
fake_dir <- file.path(tempdir(), "fake_part3")
unlink(fake_dir, recursive = TRUE)
dir.create(fake_dir)
write_fake_file(
  file.path(fake_dir, "fake_1.rda"),
  list(c(10, 8, 6), c(12, 10, 8))
)
write_fake_file(
  file.path(fake_dir, "fake_2.rda"),
  list(c(14, 12, 10))
)
fake <- summarise_runs("^fake_[0-9]+\\.rda$", fake_dir)
curves <- fake$curves[["0.5"]]
stopifnot(fake$n == 3)
stopifnot(nrow(curves) == 3)
stopifnot(isTRUE(all.equal(unname(colMeans(curves)), c(12, 10, 8))))
stopifnot(isTRUE(all.equal(unname(fake$s_old), c(15, 15, 15))))
stopifnot(isTRUE(all.equal(unname(fake$s_new[, "0.5"]), c(8, 8, 8))))
fake_3 <- file.path(fake_dir, "fake_3.rda")
write_fake_file(fake_3, list(c(10, 8, 6)), speciation_rate = 0.005)
stopifnot(inherits(
  try(summarise_runs("^fake_[0-9]+\\.rda$", fake_dir), silent = TRUE),
  "try-error"
))
unlink(fake_3)
stopifnot(inherits(
  try(summarise_runs("^no_such_file_.*\\.rda$", fake_dir), silent = TRUE),
  "try-error"
))
round1 <- summarise_runs("^part3_output_.*\\.rda$", data_dir = "data")
stopifnot(round1$n == 144)
old <- new.env()
load("data/part3_round1_summary.rda", envir = old)
mean_curves <- do.call(rbind, lapply(round1$curves, colMeans))
stopifnot(isTRUE(all.equal(
  unname(mean_curves), unname(old$mean_curves)
)))
stopifnot(isTRUE(all.equal(
  unname(colMeans(round1$s_new)), unname(old$summary_table$s_new)
)))
stopifnot(isTRUE(all.equal(
  unname(mean(round1$s_old)), unname(old$summary_table$s_old[1])
)))

# Test summarise_curves function
# Use all three replicates
all_runs <- summarise_curves(fake)
stopifnot(
  isTRUE(all.equal(unname(all_runs$mean_curves[1, ]), c(12, 10, 8))),
  all_runs$table$s0 == 12,
  all_runs$table$immediate_extinction == 3,
  all_runs$table$s_new == 8,
  all_runs$table$extinction_debt == 4,
  all_runs$table$t_half == 1
)
# Use only the third replicate
third <- summarise_curves(fake, rows = 3)
stopifnot(
  isTRUE(all.equal(unname(third$mean_curves[1, ]), c(14, 12, 10))),
  third$table$s0 == 14,
  third$table$immediate_extinction == 1,
  third$table$extinction_debt == 6,
  third$table$t_half == 2
)
# Selecting the third replicate twice gives exactly the same result
third_twice <- summarise_curves(fake, rows = c(3, 3))
stopifnot(identical(third_twice, third))
# The first and third replicates have the same mean curve as all three
first_third <- summarise_curves(fake, rows = c(1, 3))
stopifnot(
  isTRUE(all.equal(unname(first_third$mean_curves[1, ]), c(12, 10, 8))),
  first_third$table$t_half == 1
)
# Compare the round 1 estimates with the original summary
round1_table <- summarise_curves(round1)$table
for (column in c("s0", "s_new", "extinction_debt", "t_half")) {
  stopifnot(isTRUE(all.equal(
    unname(round1_table[[column]]),
    unname(old$summary_table[[column]])
  )))
}

# Test bootstrap_t_half function
# Identical curves give a confidence interval of [2, 2]
same <- fake
same$curves[["0.5"]] <- rbind(c(14, 12, 10), c(14, 12, 10), c(14, 12, 10))
same_boot <- bootstrap_t_half(same, n_boot = 20)
stopifnot(
  same_boot$ci$lower == 2,
  same_boot$ci$upper == 2,
  same_boot$ci$n_na == 0
)
# The expected probability of t_half = 2 is 10/27
set.seed(1)
fake_boot <- bootstrap_t_half(fake, n_boot = 10000)
values <- fake_boot$boot_values[, "0.5"]
stopifnot(all(values %in% c(1, 2)))
p_two <- mean(values == 2)
stopifnot(p_two >= 0.35, p_two <= 0.39)
# The same seed reproduces the entire bootstrap result
set.seed(2)
boot_1 <- bootstrap_t_half(fake, n_boot = 50)
set.seed(2)
boot_2 <- bootstrap_t_half(fake, n_boot = 50)
stopifnot(identical(boot_1, boot_2))
# Time the round 1 bootstrap and check each point estimate against its CI
set.seed(1)
elapsed <- system.time({
  round1_boot <- bootstrap_t_half(round1, n_boot = 1000)
})
print(elapsed)
ci <- round1_boot$ci
ci$t_half <- summarise_curves(round1)$table$t_half
ci$inside <- ci$t_half >= ci$lower & ci$t_half <= ci$upper
print(ci, row.names = FALSE)
if (!isTRUE(all(ci$inside))) {
  warning("Check the fractions where 'inside' is FALSE or NA.")
}
