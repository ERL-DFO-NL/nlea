#' An internal function to save NLEA data.frames as .csv files
#'
#' @param data Data frame with columns `series`, `year`, `gear`, `fg` and
#'   `value`. Proportions are calculated within the function. Defaults to
#'   `fg_scaled_biomass`.
#' @param filename Character. Name of the csv file to save
#' @param ... Column names and associated values by which to filter the data before saving
#'
#' @return NULL. Saves a csv file from package data..
#' @import readr, dplyr
#' @importFrom rlang .data
#'
#' @examples
#' df <- data("fg_biomass")
#' rdata_to_csv(df, "fg_biomass.csv", subset = NULL)
#'
#' rdata_to_csv(df, "fg_biomass_2J3K.csv",
#'              subset = ()
#'              )


<<<<<<< HEAD
rdata_to_csv <- function(data = fg_biomass,
                         filename,
                         ...) {

  filters <- list(...)
  if(!is.null(filters)){
    sapply(names(filters), \(f)data <<- data |> dplyr::filter(get(f) == filters[[f]]))
  }

  tryCatch({
    readr::write_csv(data, filename)
  }, error = \(e)message("The following error occurred:\n", e,
                         "Please check the filename or data are correctly defined."))
=======
rdata_to_csv <- function(data = fg_scaled_biomass,
                         filename,
                         ...) {

  data <- data(data)
  filters <- list(...)
  if(!is.null(filters)){
    sapply(names(filters), \(f)data <<- data |> dplyr::filter(get(f) == filters[[f]]))
    data
  }

  tryCatch({
    readr::write_csv(data(data), filename)
  }, error = \(e)message("The following error occurred: ", e,
                         ". Please check the filename or data are correctly defined."))
  return()
>>>>>>> 8c6ccf9d43f0d5156bb947270acb4eab69ba4100

}



<<<<<<< HEAD
=======

>>>>>>> 8c6ccf9d43f0d5156bb947270acb4eab69ba4100
#' A building function that saves data as .csv files in a local folder upon installation
#'
#' @param folder Character. Name of the folder in which to save .csv files of internal data.frames
#' @param ... Column names and associated values by which to filter the data before saving
#'
#' @return NULL. Saves a csv file from package data..
#' @import readr, dplyr
#' @importFrom rlang .data
#'
#' @examples
#' generate_csv()


generate_csv <- function(folder = "data-csv",
                         ...) {

  datasets <- c("fg_biomass",
                "fg_abundance",
                "fg_scaled_biomass",
                "fg_biomass_abundance_ratio",
                "nlci"
                )
  if(!dir.exists(folder)){
    dir.create(folder)
  }
<<<<<<< HEAD
  sapply(datasets, \(f){rdata_to_csv(get(f), filename = paste0(folder,"/",f,".csv"), ...)})
  return(0)

}


=======
  sapply(datasets, \(f)rdata_to_csv(f, filename = paste(folder,f,".csv",sep="/"), ...))

}

>>>>>>> 8c6ccf9d43f0d5156bb947270acb4eab69ba4100
generate_csv()
