species_richness <- function(community){
  # Calculate species richness (number of unique species) in the community
  richness <- length(unique(community))
  return(richness)
}

init_community_max <- function(size){
  # Initialize a community with maximum species richness
  community <- 1:size
  return(community)
}

init_community_min <- function(size){
  # Initialize a community with minimum species richness
  community <- rep(1, size)
  return(community)
}

choose_two <- function(size){
  # Randomly choose two individuals from the community
  if (size < 2) {
    stop("Community size must be at least 2 to choose two individuals.")
  }
  chosen <- sample(1:size, size = 2, replace = FALSE)
  return(chosen)
}

neutral_step <- function(community, speciation_rate){
  # Perform a neutral step in the community
  size <- length(community)
  chosen <- choose_two(size) # randomly choose two individuals
  if (rbinom(1, 1, speciation_rate) == 1) {
    # Speciation event: replace one individual with a new species
    new_species <- max(community) + 1
    community[chosen[1]] <- new_species
  } else {
    # Neutral event: replace one individual with the other
    community[chosen[1]] <- community[chosen[2]]
  }
  return(community)
}

neutral_generation <- function(community, speciation_rate){
  # Perform a full generation of neutral steps
  size <- floor(length(community)/ 2)  # one generation = J/2 neutral steps (worksheet); floor() for odd J
  for (i in 1:size) {
    community <- neutral_step(community, speciation_rate)
  }
  return(community)
}

species_abundance <- function(community){
  # Calculate species abundance (number of individuals per species) in the community
  abundance <- sort(as.vector(table(community)), decreasing = TRUE)
  return(abundance)
}

octaves <- function(abundance){
  # Calculate octaves (log2 bins) of species abundance
  bins <- floor(log2(abundance)) + 1
  octaves <- tabulate(bins, nbins = max(bins))
  return(octaves)
}

sum_vect <- function(x, y) {
  # add two vectors element-wise, padding the shorter one with zeros; the same as in Demographic.R
  if (length(x) < length(y)) {
    x <- c(x, rep(0, length(y) - length(x)))
  } else if (length(y) < length(x)) {
    y <- c(y, rep(0, length(x) - length(y)))
  }
  return(x + y)
}

richness_time_series <- function(community, speciation_rate, n_generations){
  # Simulate species richness over time for a given number of generations
  richness <- numeric(n_generations + 1)
  richness[1] <- species_richness(community)
  for (g in seq_len(n_generations)) {
    community <- neutral_generation(community, speciation_rate)
    richness[g + 1] <- species_richness(community)
  }
  return(richness)
}

mean_octaves <- function(community, speciation_rate, burn_in, n_samples, interval) {
  # Burn-in period
  for (g in seq_len(burn_in)) {
    community <- neutral_generation(community, speciation_rate)
  }
  
  total <- 0
  
  for (s in 1:n_samples) {
    for (g in seq_len(interval)) {
      community <- neutral_generation(community, speciation_rate)
    }
    oct <- octaves(species_abundance(community))
    total <- sum_vect(total, oct)
  }
  result <- total / n_samples
  return(result)
}
