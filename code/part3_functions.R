habitat_loss <- function(community, fraction) {
  # Simulate habitat loss by randomly removing a fraction of individuals from the community
  if (fraction < 0 || fraction > 1) {
    stop("Fraction must be between 0 and 1.")
  }
  size <- length(community)
  n_keep <- round(size * (1 - fraction)) # To avoid missing individuals due to floating-point errors
  if (n_keep < 1) {
    stop("Fraction too large, would remove all individuals.")
  }
  keep_indices <- sample(1:size, size = n_keep, replace = FALSE)
  new_community <- community[keep_indices]
  return(new_community)
}
run_replicate <- function(J, speciation_rate, fractions, burn_in, n_after) {
  # use maximum richness as a consistent starting point.
  community <- init_community_max(J)
  for (g in seq_len(burn_in)) {
    community <- neutral_generation(community, speciation_rate)
  }
  richness_before <- species_richness(community)
  richness_after <- matrix(
    nrow = length(fractions),
    ncol = n_after + 1L,
    dimnames = list(as.character(fractions), as.character(0:n_after))
  )
  for (i in seq_along(fractions)) {
    # Each fraction is applied to the same community after burn-in.
    reduced_community <- habitat_loss(community, fractions[i])
    if (n_after > 0L && length(reduced_community) < 2L) {
      stop("At least two individuals must remain to simulate more generations.")
    }
    richness_after[i, ] <- richness_time_series(
      reduced_community, speciation_rate, n_after
    )
  }
  list(
    richness_before = richness_before,
    richness_after = richness_after
  )
}
