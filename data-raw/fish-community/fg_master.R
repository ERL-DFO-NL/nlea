# FG biomass, abundance, ba with 95CI Run code line-by-line and check plots.
#  See ?FG_bmass.abund.ba for details.
library(dplyr)

FG_master <- readr::read_csv("C:/Users/MALAYNYC/Documents/1_ECOSYSTEMS/RVS_Plots/2026_Spring/Output/1Data_BMAB/fg_output_CI.csv")
# add any CI columns that don't exist yet as NA
#dat[setdiff(ci_cols, names(dat))] <- NA_real_

dat <- FG_master

# Renaming so that "scaled biomass" is just biomass, and unscaled biomass named accordingly.

dat <- dat |>
  rename(bmass = sca.bmass,
         var.bmass = sca.var.bmass,
         bmass.norm = sca.bmass.norm,
         bmass.pr = sca.bmass.pr,
         unscaled.bmass = bmass,
         unscaled.var.bmass = var_bmass)

colnames(dat)

# Make long
vars    <- c("bmass", "abund", "unscaled.bmass","ba")
ci_cols <- c("bmass.ci2.5", "bmass.ci97.5",
             "unscaled.bmass.ci2.5", "unscaled.bmass.ci97.5",
             "abund.ci2.5", "abund.ci97.5")

FG_long <- dat |>
  select(name, gear, yr, fg, all_of(vars), all_of(ci_cols)) |>
  rename_with(~ paste0(.x, ".value"), all_of(vars)) |>
  tidyr::pivot_longer(
    cols          = -c(name, gear, yr, fg),
    names_to      = c("variable", ".value"),
    names_pattern = "^(.*)\\.(value|ci2\\.5|ci97\\.5)$"
  ) |>
  rename(series = name,
         year = yr,
         low = "ci2.5",
         high = "ci97.5")

# filter
fg_biomass <- filter(FG_long,
                     variable == "bmass") |>
  select(-"variable")

fg_abundance <- filter(FG_long,
                       variable == "abund") |>
  select(-"variable")

fg_unscaled_biomass <- filter(FG_long,
                            variable == "unscaled.bmass") |>
  select(-"variable")

fg_biomass_abundance_ratio <- filter(FG_long,
                                     variable == "ba") |>
  select(-"variable")

# store axis labels as attributes for each df

# fg_biomass
attr(fg_biomass, "y_label") <- "RV Biomass (thousand tons)"
attr(fg_biomass, "x_label") <- "Year"

# fg_scaled_biomass
attr(fg_unscaled_biomass, "y_label") <- "RV Biomass (thousand tons)"
attr(fg_unscaled_biomass, "x_label") <- "Year"

# fg_abundance
attr(fg_abundance, "y_label") <- "RV Abundance (millions)"
attr(fg_abundance, "x_label") <- "Year"

# # fg_biomass_abundance_ratio - revisit
# attr(fg_biomass_abundance_ratio, "y_label") <- "BA Ratio (Anomaly)"
# attr(fg_biomass_abundance_ratio, "x_label") <- "Year"

# create class objects
class(fg_biomass) <- c("nlea_rv_index",
                     class(fg_biomass))

class(fg_unscaled_biomass) <- c("nlea_rv_index",
                     class(fg_unscaled_biomass))

class(fg_abundance) <- c("nlea_rv_index",
                       class(fg_abundance))

# create data files
usethis::use_data(fg_biomass,
                  overwrite = TRUE)

usethis::use_data(fg_abundance,
                  overwrite = TRUE)

usethis::use_data(fg_unscaled_biomass,
                  overwrite = TRUE)

usethis::use_data(fg_biomass_abundance_ratio,
                  overwrite = TRUE)

