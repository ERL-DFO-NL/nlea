# FG biomass, abundance, ba with 95CI Run code line-by-line and check plots.
#  See ?FG_bmass.abund.ba for details.
library(dplyr)

FG_master <- readr::read_csv("C:/Users/MALAYNYC/Documents/1_ECOSYSTEMS/RVS_Plots/2026_Spring/Output/1Data_BMAB/fg_output_CI.csv")
# add any CI columns that don't exist yet as NA
#dat[setdiff(ci_cols, names(dat))] <- NA_real_

dat <- FG_master

dat <- dat |>
  rename(sca.bmass.ci2.5  = bmass.ci2.5,
         sca.bmass.ci97.5 = bmass.ci97.5)
colnames(dat)
# Make long
vars    <- c("bmass", "abund", "sca.bmass","ba")
ci_cols <- c("sca.bmass.ci2.5", "sca.bmass.ci97.5", "abund.ci2.5", "abund.ci97.5")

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
                     variable == "bmass") %>%
  select(-"variable")

fg_abundance <- filter(FG_long,
                       variable == "abund") %>%
  select(-"variable")

fg_scaled_biomass <- filter(FG_long,
                            variable == "sca.bmass") %>%
  select(-"variable")

fg_biomass_abundance_ratio <- filter(FG_long,
                                     variable == "ba") %>%
  select(-"variable")

# store axis labels as attributes for each df

# fg_biomass
attr(fg_biomass, "y_label") <- "RV Biomass (thousand tons)"
attr(fg_biomass, "x_label") <- "Year"

# fg_scaled_biomass
attr(fg_scaled_biomass, "y_label") <- "RV Biomass (thousand tons)"
attr(fg_scaled_biomass, "x_label") <- "Year"

# fg_abundance
attr(fg_abundance, "y_label") <- "RV Abundance (millions)"
attr(fg_abundance, "x_label") <- "Year"

# # fg_biomass_abundance_ratio - revisit
# attr(fg_biomass_abundance_ratio, "y_label") <- "BA Ratio (Anomaly)"
# attr(fg_biomass_abundance_ratio, "x_label") <- "Year"

# create class objects
class(fg_biomass) <- c("nlea_rv_index",
                     class(fg_biomass))

class(fg_scaled_biomass) <- c("nlea_rv_index",
                     class(fg_scaled_biomass))

class(fg_abundance) <- c("nlea_rv_index",
                       class(fg_abundance))

# create data files
usethis::use_data(fg_biomass,
                  overwrite = TRUE)

usethis::use_data(fg_abundance,
                  overwrite = TRUE)

usethis::use_data(fg_scaled_biomass,
                  overwrite = TRUE)

usethis::use_data(fg_biomass_abundance_ratio,
                  overwrite = TRUE)

