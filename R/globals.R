# These come from non-standard evaluation in dplyr and ggplot2 calls.
# Silence them in one file, for example R/globals.R:


utils::globalVariables(c(
  "facet_group", "fg", "gear", "has_data", "high", "label", "low", "prop",
  "series", "total_biomass", "value", "variable", "year", "year_group"
))
