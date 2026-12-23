#' Save an 'nlea' data frame as a .csv file
#'
#' Filters a package data frame on any number of columns, then writes the
#' result to a .csv file. Internal helper used by [generate_csv()].
#'
#' @param data Data frame with columns `series`, `year`, `gear`, `fg` and
#'   `value`. Proportions are calculated within the function. Defaults to
#'   `fg_scaled_biomass`.
#' @param filename Character. Path of the .csv file to write.
#' @param ... Named filters applied before saving. Each name must be a column
#'   in `data`, and each value the level to keep, e.g. `area = "2J3K"`.
#'
#' @return `NULL`, invisibly. Called for its side effect of writing a .csv file.
#' @keywords internal
#'
#' @examples
#' \dontrun{
#' rdata_to_csv(fg_biomass, "fg_biomass.csv")
#' rdata_to_csv(fg_biomass, "fg_biomass_2J3K.csv", area = "2J3K")
#' }

rdata_to_csv <- function(data, filename, ...) {

  filters <- list(...)
  for (col in names(filters)) {
    data <- dplyr::filter(data, .data[[col]] == filters[[col]])
  }

  tryCatch(
    readr::write_csv(data, filename),
    error = \(e) message("The following error occurred: ", conditionMessage(e),
                         ". Please check the filename or data are correctly defined.")
  )
  invisible(filename)
}


#' Save package data frames as .csv files in a local folder
#'
#' Writes each of the package's internal data frames to a .csv file in
#' `folder`. The folder is created if it does not exist.
#'
#' @param folder Character. Name of the folder in which to save .csv files.
#'   Defaults to `"data-csv"`.
#' @param ... Named filters passed to [rdata_to_csv()], applied to every
#'   dataset before saving.
#'
#' @return `NULL`, invisibly. Called for its side effect of writing .csv files.
#' @export
#'
#' @examples
#' \dontrun{
#' generate_csv()
#' generate_csv("data-csv-2J3K", area = "2J3K")
#' }


generate_csv <- function(folder = "data-csv",
                         ...) {

  datasets <- c("fg_biomass",
                "fg_abundance",
                "fg_scaled_biomass",
                "fg_biomass_abundance_ratio",
                "nlci")

  ns <- environment(generate_csv)

  if (!dir.exists(folder)) {
    dir.create(folder)
  }

  invisible(lapply(datasets, \(f) {
    if (!exists(f, envir = ns, inherits = FALSE)) {
      stop("Dataset '", f, "' not found in the package. ",
           "Check that data/", f, ".rda exists and was loaded.", call. = FALSE)
    }
    rdata_to_csv(get(f, envir = ns),
                 filename = file.path(folder, paste0(f, ".csv")),
                 ...)
  }))
}
