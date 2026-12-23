# Helper for creating csv



build_with_csv <- function(...) {
  devtools::load_all(quiet = TRUE)   # makes the data/ objects available
  generate_csv(folder = "inst/extdata/csv")
  devtools::build(...)
}

build_with_csv()
