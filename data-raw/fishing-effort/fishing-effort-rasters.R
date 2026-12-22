# https://open.canada.ca/data/en/dataset/273df20a-47ae-42c0-bc58-01e451d4897a

# Fishing effort has been standardized into percentiles, whereby the top 20th
# percentile of intensity (cell values ≥20) represent cells containing the most
# intense fishing activities.

library(arcpullr)
library(sf)
library(terra)

# NAFO Layer
NAFO <- get_spatial_layer("https://egisp.dfo-mpo.gc.ca/arcgis/rest/services/open_data_donnees_ouvertes/nafo_subareas_divisions_subdivisions/MapServer/0")

# Function to plot fishing effort data from DFO Open Data

plotfishingeffort <- function(
    source = "Combined",
    fishery = "All fisheries",
    year = "2005-2023",
    xmin = 400000,
    ymin = 4800000,
    xmax = 1650000,
    ymax = 6800000,
    crs = 26920,
    plot = TRUE,
    add_coast = TRUE,
    add_nafo = TRUE
) {

  # Available fisheries
  fisheries <- c(
    "All fisheries",
    "All fisheries excluding pelagic",
    "Clam",
    "Crab Offshore",
    "Echinoderm",
    "Fixed",
    "Fixed Mobile",
    "Groundfish Fixed",
    "Groundfish Mobile",
    "Mobile",
    "Other",
    "Pelagic",
    "Scallop",
    "Shrimp",
    "Whelk"
  )

  # Match source
  source <- match.arg(
    source,
    c("Combined", "Logbook", "VMS")
  )

  # Match fishery
  fishery <- match.arg(fishery, fisheries)

  # Layer IDs for each source
  layer_lookup <- list(

    Combined = c(
      80, 81, 82, 83, 84,
      85, 86, 87, 88, 89,
      90, 91, 92, 93, 94
    ),

    Logbook = c(
      96, 97, 98, 99, 100,
      101, 102, 103, 104, 105,
      106, 107, 108, 109, 110
    ),

    VMS = c(
      113, 114, 115, 116, 117,
      118, 119, 120, 121, 122,
      123, 124, 125, 126, 127
    )
  )

  names(layer_lookup$Combined) <- fisheries
  names(layer_lookup$Logbook) <- fisheries
  names(layer_lookup$VMS) <- fisheries

  # Determine layer ID
  layer <- unname(layer_lookup[[source]][fishery])

  # Handle VMS 2005-2021 layer
  if (year == "2005-2021") {

    if (source == "VMS" &&
        fishery == "All fisheries") {

      layer <- 112

    } else {

      stop(
        "The 2005-2021 layer is only available for ",
        "VMS - All fisheries."
      )
    }

  } else if (year != "2005-2023") {

    stop("Year must be '2005-2023' or '2005-2021'.")

  }

  # ArcGIS MapServer URL
  url <- paste0(
    "https://egisp.dfo-mpo.gc.ca/arcgis/rest/services/",
    "open_data_donnees_ouvertes/",
    "fishing_effort_sba_atlantic_and_eastern_arctic_en/MapServer"
  )

  # Create study area
  study_area <- sf::st_sf(
    geometry = sf::st_as_sfc(
      sf::st_bbox(
        c(
          xmin = xmin,
          ymin = ymin,
          xmax = xmax,
          ymax = ymax
        ),
        crs = sf::st_crs(crs)
      )
    )
  )

  # Retrieve fishing effort layer
  fishingeffort <- get_map_layer(
    url = url,
    sf_object = study_area,
    layers = paste0("show:", layer),
    clip_raster = FALSE,
    add_legend = FALSE
  )

  # Plot map
  if (plot) {

    # Plot fishing effort raster
    plot(
      fishingeffort,
      main = paste(source, "-", fishery, "-", year)
    )

    # Get raster CRS
    raster_crs <- terra::crs(fishingeffort)

    # --------------------------------
    # Add coastline
    # --------------------------------

    if (add_coast) {

      coast <- rnaturalearth::ne_countries(
        scale = 10,
        returnclass = "sf",
        continent = "North America"
      )

      # Transform coastline to raster CRS
      coast <- sf::st_transform(
        coast,
        crs = raster_crs
      )

      # Plot coastline
      plot(
        sf::st_geometry(coast),
        add = TRUE,
        col = "grey85",
        border = "grey30"
      )
    }

    # --------------------------------
    # Add NAFO boundaries and labels
    # --------------------------------

    if (add_nafo) {

      # Transform NAFO to raster CRS
      nafo_plot <- sf::st_transform(
        NAFO,
        crs = raster_crs
      )

      # Plot NAFO boundaries without fill
      plot(
        sf::st_geometry(nafo_plot),
        add = TRUE,
        col = NA,
        border = "black",
        lwd = 0.8
      )

      # Get label locations
      label_points <- sf::st_point_on_surface(
        nafo_plot
      )

      # Extract coordinates
      coords <- sf::st_coordinates(label_points)

      # Add NAFO division labels
      text(
        x = coords[, 1],
        y = coords[, 2],
        labels = nafo_plot$DIV,
        cex = 0.8,
        col = "black",
        font = 2
      )
    }
  }

  # Return fishing effort raster
  invisible(fishingeffort)
}


# Example
plotfishingeffort(
  source = "Combined",
  fishery = "All fisheries"
)




