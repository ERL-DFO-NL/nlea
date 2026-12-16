# Bottom Temp and Salinity from CABOTS index
# Run code line-by-line and check plots.
#  See ?CABOTS for details.

library(dplyr)
library(purrr)

# From Jon Coyne and Fred Cyr.
# data-raw file created by Hannah Munro & Chelsea Malayny

# The Canadian Atlantic Bottom Observations Temperature-Salinity (CABOTS) data
# product contains measurements in Atl Canada and Eastern Arctic since 1980.
# We use the NAFO divisional statistics which are available on FRDR at NAFO and
# EPU scale under "CABOTS_csv_regionalaverage" folder

# doi: https://doi.org/10.20383/103.0969

# Citation:
# Coyne, Jonathan; Fisheries and Oceans Canada; Northwest Atlantic Fisheries Centre
# Cyr, Frédéric; Fisheries and Oceans Canada; Northwest Atlantic Fisheries Centre

# This data raw process begins with requesting then downloading "CABOTS_csv_regionalaverage"
# .ZIP file from FRDR.

#list folder of zip file, adjust as needed and update each year!
folder <- "C:/Users/MALAYNYC/Downloads/FRDR_dataset_964_download_200_202612091150/CABOTS_csv_regionalaverage"

# create tibble to read in files using a function below... easier than manually
# as there are 15 datasets
series_tbl <- dplyr::bind_rows(
  tibble::tibble(season = "fall",   area_level = "Division",
                 area = c("2G", "2H", "2J", "3K", "3L", "3N", "3O")),
  tibble::tibble(season = "spring", area_level = "Division",
                 area = c("3L", "3N", "3O", "3Ps")),
  tibble::tibble(season = "fall",   area_level = "EPU",
                 area = c("2GH_labradorshelf", "2J3K_newfoundlandshelf", "3LNO_grandbanks")),
  tibble::tibble(season = "spring", area_level = "EPU",
                 area = "3LNO_grandbanks")
)

# read file and add series and level columns
read_series <- function(season, area, area_level) {
  path <- file.path(folder, paste0(season, "_", area, "_regional_averages.csv"))
  if (!file.exists(path)) stop("File not found: ", path)

  readr::read_csv(path, show_col_types = FALSE) |>
    dplyr::mutate(
      series     = paste0(area, "_", tools::toTitleCase(season)),
      area_level = area_level
    )
}

# read in data using function and tibble, then bind rows of all series
all_series <- purrr::pmap(series_tbl, read_series) |>
  dplyr::bind_rows()

# rename EPU series variables and remove unwanted columns
all_series <- all_series |>
  dplyr::mutate(
    series = dplyr::recode(
      series,
      "2GH_Fall"    = "2GH_labradorshelf_Fall",
      "2J3K_Fall"   = "2J3K_newfoundlandshelf_Fall",
      "3LNO_Fall"   = "3LNO_grandbanks_Fall",
      "3LNO_Spring" = "3LNO_grandbanks_Spring"
    )) |>
  dplyr::rename(year = '...1') |>
  dplyr::select(year, series, Tmean, Smean)

# calculate climatological average (1991-2020) per variable per series
# this will need to be updated when new sliding year/time scale introduced
# fix to calculate anomaly instead of climatology -- based on climatology


all_series <- all_series |>
  dplyr::group_by(series) |>
  dplyr::mutate(
    Tclim = mean(Tmean[year >= 1991 & year <= 2020], na.rm = TRUE),
    Sclim = mean(Smean[year >= 1991 & year <= 2020], na.rm = TRUE)
  ) |>
  dplyr::mutate(
    Tclim_sd = sd(Tmean[year >= 1991 & year <= 2020]),
    Sclim_sd = sd(Smean[year >= 1991 & year <= 2020])
  ) |>
  dplyr::mutate(
    Tanom = (Tmean - Tclim)/Tclim_sd,
    Sanom = (Smean - Sclim)/Sclim_sd
  ) |>
  dplyr::ungroup() |>
  dplyr::relocate(Tclim, .after = Tmean) |>
  dplyr::relocate(Sclim, .after = Smean)

cabots <- all_series

#separate temp and salinity
cabots_t <- cabots |>
  dplyr::select(year, series, Tmean, Tclim, Tclim_sd, Tanom) |>
  dplyr::rename("mean" = "Tmean",
                "climatology" = "Tclim",
                "sd" = "Tclim_sd",
                "anomaly" = "Tanom")

cabots_s <- cabots |>
  dplyr::select(year, series, Smean, Sclim, Sclim_sd, Sanom) |>
  dplyr::rename("mean" = "Smean",
                "climatology" = "Sclim",
                "sd" = "Sclim_sd",
                "anomaly" = "Sanom")


class(cabots_t) <- c("nlea_cabots",
                 class(cabots_t))

class(cabots_s) <- c("nlea_cabots",
                     class(cabots_s))

usethis::use_data(cabots_t,
                  overwrite = TRUE)

usethis::use_data(cabots_s,
                  overwrite = TRUE)
