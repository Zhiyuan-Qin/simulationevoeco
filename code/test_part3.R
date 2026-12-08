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
