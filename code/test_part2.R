# Tests for the functions in part2_functions.R
# Run from the repository root: source("code/test_part2.R")

source("code/part2_functions.R")

stopifnot(species_richness(c(1, 1, 2, 3, 3, 3)) == 3)  # 3 unique species
stopifnot(identical(init_community_max(5), 1:5)) # max richness
stopifnot(identical(init_community_min(5), rep(1, 5))) # min richness
stopifnot(species_richness(init_community_max(5)) == 5)
stopifnot(species_richness(init_community_min(5)) == 1)

# Test choose_two function
for(i in 1:1000) {
  chosen <- choose_two(5)
  stopifnot(length(chosen) == 2) # should return two individuals
  stopifnot(all(chosen >= 1 & chosen <= 5)) # should be within the community size
  stopifnot(chosen[1] != chosen[2]) # should not choose the same individual
}

# Test neutral_step function
for(i in 1:1000) {
  community <- c(1, 1, 2, 3, 3, 3, 4, 5)
  new_community <- neutral_step(community, speciation_rate = 0.1)
  after <- species_richness(new_community)
  before <- species_richness(community)
    stopifnot(length(new_community) == length(community)) # size should remain the same
    stopifnot(abs(after - before) <= 1) # richness can change by at most 1
  new_community_0 <- neutral_step(community, speciation_rate = 0)
  after_0 <- species_richness(new_community_0)
    stopifnot(after_0 <= before) # richness should not increase with speciation_rate = 0
  new_community_1 <- neutral_step(community, speciation_rate = 1)
    stopifnot(max(new_community_1) == max(community) + 1)
}
community <- c(1, 1, 2, 3, 3, 3, 4, 5)
set.seed(1)
result1 <- neutral_step(community, speciation_rate = 0.5)
set.seed(1)
result2 <- neutral_step(community, speciation_rate = 0.5)
stopifnot(identical(result1, result2))

# Test neutral_generation function
community <- c(1, 1, 2, 3, 3, 3, 4, 5)
new_community <- neutral_generation(community, speciation_rate = 0.1)
stopifnot(length(new_community) == length(community)) # size should remain the same
new_community_0 <- neutral_generation(community, speciation_rate = 0)
before <- species_richness(community)
after_0 <- species_richness(new_community_0)
stopifnot(after_0 <= before) # richness should not increase with speciation_rate = 0
set.seed(1)
result1 <- neutral_generation(community, speciation_rate = 0.5)
set.seed(1)
result2 <- neutral_generation(community, speciation_rate = 0.5)
stopifnot(identical(result1, result2))
community_odd <- c(1, 1, 2, 3, 3)
stopifnot(max(neutral_generation(community_odd, speciation_rate = 1)) == max(community_odd) + 2)

# Test species_abundance function
stopifnot(identical(species_abundance(c(1, 1, 2, 3, 3, 3)), c(3L, 2L, 1L)))

# Test octaves function
stopifnot(identical(octaves(c(1, 2, 3, 4, 8)), c(1L, 2L, 1L, 1L)))
stopifnot(identical(octaves(c(5, 5)), c(0L, 0L, 2L)))

# Test sum_vect function
stopifnot(identical(sum_vect(c(1, 2), c(1, 1, 1)), c(2, 3, 1)))
stopifnot(identical(sum_vect(c(1, 1, 1), c(1, 2)), c(2, 3, 1)))
stopifnot(identical(sum_vect(c(1, 2), c(3, 4)), c(4, 6)))

# Test richness_time_series function
community <- c(1, 1, 2, 3, 3, 3, 4, 5)
richness <- richness_time_series(community, speciation_rate = 0.1, n_generations = 10)
stopifnot(length(richness) == 11) # should return a vector of length n_generations + 1
stopifnot(richness[1] == species_richness(community)) # first value should be the initial richness
richness_0 <- richness_time_series(init_community_min(20), speciation_rate = 0, n_generations = 10)
stopifnot(all(richness_0 == 1))
stopifnot(richness_time_series(init_community_max(20), 0.1, 10)[1] == 20)
stopifnot(richness_time_series(init_community_min(20), 0.1, 10)[1] == 1)
stopifnot(identical(richness_time_series(init_community_max(20), 0.1, 0), 20))

# Test mean_octaves function
stopifnot(identical(mean_octaves(init_community_min(20), 0, 10, 5, 2), c(0, 0, 0, 0, 1)))
result <- mean_octaves(init_community_max(20), 0.1, 10, 5, 2)
stopifnot(sum(result) >= 1 & sum(result) <= 20)
set.seed(1)
result1 <- mean_octaves(init_community_max(20), 0.1, 10, 5, 2)
set.seed(1)
result2 <- mean_octaves(init_community_max(20), 0.1, 10, 5, 2)
stopifnot(identical(result1, result2))
set.seed(1)
a <- mean_octaves(init_community_max(20), 0.1, burn_in = 0, n_samples = 1, interval = 1)
set.seed(1)
b <- octaves(species_abundance(neutral_generation(init_community_max(20), 0.1)))
stopifnot(identical(a, b / 1))
