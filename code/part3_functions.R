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
