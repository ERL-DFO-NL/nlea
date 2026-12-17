# https://open.canada.ca/data/en/dataset/273df20a-47ae-42c0-bc58-01e451d4897a

# Fishing effort has been standardized into percentiles, whereby the top 20th
# percentile of intensity (cell values ≥20) represent cells containing the most
# intense fishing activities.

library(arcpullr)
library(sf)
library(terra)

# MapServer URL
url <- "https://egisp.dfo-mpo.gc.ca/arcgis/rest/services/open_data_donnees_ouvertes/fishing_effort_sba_atlantic_and_eastern_arctic_en/MapServer"

# Define study area
study_area <- st_sf(
  geometry = st_as_sfc(
    st_bbox(
      c(
        xmin = 400000,
        ymin = 4800000,
        xmax = 1650000,
        ymax = 6800000
      ),
      crs = st_crs(26920) # NAD83 UTM Zone 20N
    )
  )
)

# Request layer 80
# This is the combined (VMS + logbook) percentiles for all fisheries 2005-2023
fishingeffort <- get_map_layer(
  url = url,
  sf_object = study_area,
  layers = "show:80",
  clip_raster = FALSE,
  add_legend = FALSE
)

plot(fishingeffort)

