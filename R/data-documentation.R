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
#'   \item{yr}{Year}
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

#' Newfoundland and Labrador Climate Index (ea_data)
#'
#' The Newfoundland and Labrador (NL) climate index aims to describe the environmental conditions on the NL shelf
#'  and in the Northwest Atlantic as a whole. It consists of annual normalized anomalies of 10 subindices with
#'  equal contribution: Winter North Atlantic Oscillation, air temperature, sea ice, icebergs, sea surface temperature,
#'  vertically-averaged temperature and salinity at Station~27, cold intermediate layer (CIL) core temperature at Station~27,
#'  CIL area on 3 hydrographic sections and bottom temperature on the NL shelf.
#'  This index runs from 1951 to 2019 and will be updated annually.
#'
#' @format An `ea_data` object with:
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

