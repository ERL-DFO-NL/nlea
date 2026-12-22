#' Functional group indexes
#'
#' Indexes of biomass, abundance, scaled biomass, and the ratio of scaled
#' biomass to abundance at the functional group level. Updated November 18,
#' 2026, up to the Fall 2025 survey.
#'
#' @format A tibble (`tbl_df`) with the following columns:
#' \describe{
#'   \item{series}{Ecosystem production unit and season, including 2J3KL (character)}
#'   \item{gear}{Name of gear (numeric, 1 to 12)}
#'   \item{year}{Year}
#'   \item{fg}{Functional group}
#'   \item{variable}{Variable name: \code{bmass} is biomass in tonnes, \code{abund}
#'     is abundance in thousands, \code{sca.bmass} is scaled biomass in campelen
#'     units, and \code{ba} is the ratio of scaled biomass to abundance}
#'   \item{value}{Index}
#'   \item{low}{Lower 2.5 percent confidence limit, assuming a gamma distribution}
#'   \item{high}{Upper 97.5 percent confidence limit, assuming a gamma distribution}
#' }
#'
#' @source Generated in \code{data-raw/fg_master.R}
#' @author Hannah Munro
#' @name fg_biomass
#' @docType data
#' @keywords datasets
"fg_biomass"

#' @rdname fg_biomass
"fg_abundance"

#' @rdname fg_biomass
"fg_scaled_biomass"

#' @rdname fg_biomass
"fg_biomass_abundance_ratio"

#' Newfoundland and Labrador Climate Index
#'
#' The Newfoundland and Labrador (NL) climate index aims to describe the environmental conditions on the NL shelf
#'  and in the Northwest Atlantic as a whole. It consists of annual normalized anomalies of 10 subindices with
#'  equal contribution: Winter North Atlantic Oscillation, air temperature, sea ice, icebergs, sea surface temperature,
#'  vertically-averaged temperature and salinity at Station~27, cold intermediate layer (CIL) core temperature at Station~27,
#'  CIL area on 3 hydrographic sections and bottom temperature on the NL shelf.
#'  This index runs from 1951 to 2019 and will be updated annually.
#'
#' @format An `nlea_nlci` object with:
#' \describe{
#'    \item{data}{A tibble:
#'     \describe{
#'       \item{year}{year (numeric)}
#'       \item{variable}{index name (character)}
#'       \item{value}{noramlized anomaly (numeric)}
#'     }
#'   }
#' }
#' @docType data
#' @name nlci
#' @author Hannah Munro
#' @source \url{https://doi.org/10.20383/101.0301}
"nlci"

#' @rdname nlci
"nlci_sub"


#' Landings for the Newfoundland Region
#'
#' @format An `tbl_df` object with:
#' \describe{
#'    \item{data}{A tibble:
#'     \describe{
#'       \item{NAFO}{NAFO division (character)}
#'       \item{Year}{year (numeric)}
#'       \item{Species Group}{species group (character)}
#'       \item{Functional Guild}{functional guild (character)}
#'       \item{Functional Group}{functional group (character)}
#'       \item{Landings}{total catch weight (numeric)}
#'   }
#' }
#' @docType data
#' @name landings
#' @author Nick Gullage
#' @source \url{https://doi.org/10.20383/101.0301}
"landings"

#' Ratios of catches to TCI for all Functional Guilds and Ecosystem Production Units (EPUs) across
#' the Newfoundland region. TCI is the Total Catch Index, a metric designed to provide a stock reference point
#' of total biomass for a Functional Guild defined using the total Ecosystem Production Potential (EPP) and
#' Fishery Production Potential (FPP).
#'
#' @format An `tbl_df` object with:
#' \describe{
#'    \item{data}{A tibble:
#'     \describe{
#'       \item{Year}{year (numeric)}
#'       \item{EPU}{ecosystem production unit (character)}
#'       \item{Functional Guild}{functional Guild (character)}
#'       \item{Catch/TCI}{ratio of catch to TCI (numeric)}
#'   }
#' }
#' @docType data
#' @name TCIratios
#' @author Nick Gullage
#' @source \url{https://doi.org/10.20383/101.0301}
"TCIratios"


#' CABOTS
#'
#' The Canadian Atlantic Bottom Observations Temperature-Salinity (CABOTS) data
#' product is a gridded sea floor temperature and salinity data product,
#' containing measurements in Atlantic Canada and Eastern Arctic since 1980.
#' CABOTS consists of yearly seasonal maps (spring, summer, fall) on a 0.125
#' longitude by 0.125 latitude grid. Values were restricted between 39-80 degrees
#' North and 70-42 degrees West. Sea floor temperature and salinity were
#' determined using a novel interpolation methodology which acounts for land
#' barriers and potential time bias. Temperature and salinity measurements used
#' to create CABOTS were taken from CASTS. Seasonal sea floor temperature and
#' salinity measurements (original and time-adjusted) are included in 3
#' corresponding NetCDF files. Individual yearly fields are also given in csv
#' files. Finally, NAFO divisional statistics are given in csv files.
#'
#' @format An `tbl_df` object with:
#' \describe{
#'    \item{data}{A tibble:
#'     \describe{
#'       \item{year}{year (numeric)}
#'       \item{series}{Ecosystem production unit and season, including individual divisions (character)}
#'       \item{mean}{mean (numeric)}
#'       \item{climitology}{climatology 1991-2020 (numeric)}
#'       \item{sd}{standard deviation of mean (numeric)}
#'       \item{anomaly}{noramlized anomaly (numeric)}
#'     }
#'   }
#' }
#' @docType data
#' @name cabots_t
#' @author Chelsea Malayny
#' @source \url{https://doi.org/10.20383/103.0969}
"cabots_t"

#' @rdname cabots_t
"cabots_s"

