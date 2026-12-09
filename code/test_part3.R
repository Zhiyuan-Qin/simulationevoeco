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
