#' Plot TCI ratios for all functional groups across time.
#'
#' Creates a line (ribbon) plot of catches relative to the derived TCI values for each functional group.
#' EPUs can be individually selected, or if a NULL EPU is provided, all Newfoundland EPUs are
#' plotted in facets.
#'
#' @param EPU Character. A single EPU in the Newfoundland region (either 2GH,
#' 2J3K, 3LNO, or 3Ps). A NULL value will plot all EPUs.
#'
#' @return A ggplot object showing faceted or un-faceted trends of catch-to-TCI ratios
#' for EPUs in the Newfoundland region.
#'
#' @details
#' EPU is NULL by default and plots all TCI-catch ratios over time. Specifying
#' an EPU will provide a single titled plot for the EPU instead.
#'
#' The TCI ratios for the 3PS NAFO division are a range of values to account for the
#' range of TCI estimates from a temperate baseline to a arctic-boreal baseline. For all other EPUs,
#' TCI estimates assume an arctic-boreal baseline.
#'
#' @examples
#' \dontrun{
#'   plot_EPU_trend()
#'   plot_EPU_trend("3LNO")
#' }
#'
#' @importFrom dplyr  mutate rename
#' @importFrom ggplot2 ggplot aes geom_ribbon geom_line annotate
#'   scale_colour_manual scale_fill_manual scale_linetype_manual
#'   labs theme theme_bw element_text facet _wrap
#' @export

plot_EPU_trend <- function(EPU = NULL){

  data <- tciratios
  if(!is.null(EPU)) {data <- data[data$EPU == EPU,]}
  max_recorded <- max(data$Year)

  title <- dplyr::case_when(EPU == "3LNO" ~ "Grand Bank (3LNO) EPU",
                            EPU == "2J3K" ~ "Newfoundland Shelf (2J3K) EPU",
                            # EPU == "3M" ~ "Flemish Cap (3M) EPU",
                            EPU == "3Ps" ~ "Southern NL (3Ps) EPU",
                            EPU == "2GH" ~ "Labrador Shelf (2GH) EPU",
                            .default = "")

  # ymax <- 8
  # if(max(data$TCIratio, na.rm = TRUE) <= 3){
  #   ymax <- 3
  # }else if(max(data$TCIratio, na.rm = TRUE) > ymax){
  #   ymax <- max(data$TCIratio, na.rm = TRUE)
  # }

  p <- data |>
    dplyr::mutate(`Catch/TCI` = round(`Catch/TCI`, 2),
                  `Catch/TCI.Temp` = round(`Catch/TCI.Temp`, 2)) |>
    # dplyr::rename("EPP Box" = EPP_Box) |>
    ggplot(aes(x = Year)) + #, frame = EPU

    scale_fill_manual(values = c( "brown","darkgreen", "goldenrod", "blue"))+
    scale_colour_manual(values = c( "brown","darkgreen", "goldenrod", "blue"))+

    theme_bw() +
    labs(y = "Catch/TCI Ratio", x = "", title = title) +
    # ylim(0, ymax)+
    # ylim(0,12) +
    theme(
      legend.position = "bottom",
      legend.box="vertical",
      legend.text = element_text(size = 10),
      legend.title = element_text(size = 11),
      axis.text.x = element_text(
        angle = 90,
        vjust = 0.5,
        hjust = 1,
        size = 10
      ),
      axis.text.y = element_text(size = 10),
      axis.title = element_text(size = 12)
    )

  if(is.null(EPU)){
    p <- p + facet_wrap(~EPU, ncol = 2, scales = "free_y") +
      geom_ribbon(aes(ymax = `Catch/TCI`, ymin = `Catch/TCI.Temp`,
                             fill = `Functional Group`), alpha = .75) +
      scale_linetype_manual(values = c(3, 0), labels = c("Temperate", "Arctic-Boreal")) +
      # scale_colour_manual(values = rep("black", 4)) +
      geom_line(aes(y = `Catch/TCI`, colour = `Functional Group`))
  }else if(EPU == "3Ps"){
    p <- p + geom_ribbon(aes(ymax = `Catch/TCI`, ymin = `Catch/TCI.Temp`,
                             fill = `Functional Group`, colour = NULL), alpha = .75) +
      scale_linetype_manual(values = c(3, 1), labels = c("Temperate", "Arctic-Boreal"))
      # scale_colour_manual(values = rep("black", 4))
  }else{
    p <- p + geom_line(aes(y = `Catch/TCI`, colour = `Functional Group`))
  }

  p <- p + #xlim(min(data$Year), max_recorded)+
      annotate("rect", ymin = 0, ymax = 1, xmin = 1960, xmax = max_recorded,
               fill = "grey75", alpha = 0.2)+
      annotate("rect", ymin = 1, ymax = 2, xmin = 1960, xmax = max_recorded,
               fill = "grey50", alpha = 0.2)+
      annotate("rect", ymin = 2, ymax = Inf, xmin = 1960, xmax = max_recorded,
               fill = "grey15", alpha = 0.2)

  p

}



#' Plot TCI ratios for a functional group and landings for its respective species across time.
#'
#' Creates a line (ribbon) plot of TCI-catch ratios for each functional group and the total landings
#' by species grouping.
#' EPUs can be individually selected, or if a NULL EPU is provided, all Newfoundland EPUs are
#' plotted in facets.
#'
#' @param EPU Character. A single EPU in the Newfoundland region--either 2GH,
#' 2J3K, 3LNO, or 3Ps. A NULL value will plot all EPUs.
#' @param `Functional Guild` Character. A single Functional guild--either Piscivore (default),
#' Planktivore, Benthivore, or SF Benthos.
#'
#' @return A ggplot object showing faceted or un-faceted total annual catches aggregated
#' by species, and TCI and 2*TCI values for th respective EPU and Functional Guild.
#'
#' @details
#' EPU is NULL by default and plots all TCI-catch ratios over time. Specifying
#' an EPU will provide a single titled plot for the EPU instead.
#'
#' Functional Guild must be provided.
#'
#' The TCI ratios for the 3PS NAFO division are a range of values to account for the
#' range of TCI estimates from a temperate baseline to a arctic-boreal baseline. For all other EPUs,
#' TCI estimates assume an arctic-boreal baseline.
#'
#' @examples
#' \dontrun{
#'   plot_EPU_catches()
#'   plot_EPU_catches("3LNO", "SF Benthos)
#' }
#'
#' @importFrom dplyr  mutate rename
#' @importFrom ggplot2 ggplot aes geom_ribbon geom_line annotate
#'   scale_colour_manual scale_fill_manual scale_linetype_manual
#'   labs theme theme_bw element_text facet _wrap
#' @export

plot_EPU_catches <- function(EPU = NULL, FG = 'Piscivore'){

  species_data <- landings[landings$Year >= 1995 & landings$`Functional Guild` == FG,]
  tci_data <- TCIratios[TCIratios$Year >= 1995 & TCIratios$`Functional Guild` == FG,]

  species_colours <- c(
    "Atlantic halibut"      = "green2",
    "Cod"                   = "blue",
    "Haddock"               = "slateblue1",
    "Other"                 = "black",
    "Redfish"               = "red",
    "Thorny skate"          = "darkorange2",
    "Witch flounder"        = "deepskyblue",
    "American plaice"       = "chartreuse4",
    "Greenland halibut"     = "green4",
    "Mackerel"              = "steelblue2",
    "White hake"            = "lightsalmon",
    "Capelin"               = "gold",
    "Yellowtail flounder"   = "yellow",
    "Silver hake"           = "deepskyblue3",
    "Shrimp"                = "red2",
    "Squid"                 = "green3",
    "Wolffish"              = "royalblue4",
    "Scallop"               = "blue1",
    "Snow crab"             = "blue4",
    "Atlantic herring"      = "grey66",
    "Surf clam"             = "red1",
    "Lobster"               = "chocolate4",
    "Sandlance"             = "darkorange"
  )

  title <- dplyr::case_when(EPU == "3LNO" ~ "Grand Bank (3LNO) EPU",
                            EPU == "2J3K" ~ "Newfoundland Shelf (2J3K) EPU",
                            EPU == "3Ps" ~ "Southern NL (3Ps) EPU",
                            EPU == "2GH" ~ "Labrador Shelf (2GH) EPU")

  if(FG == "SF Benthos") EPP <- "Suspension Feeding Benthos"

  if(!is.null(EPU)){
    species_data <- species_data[species_data$EPU == EPU,]
    tci_data <- tci_data[tci_data$EPU == EPU,]
  }

  p <- ggplot() +
    geom_col(data = species_data,
             aes(x = Year, y = Landings/1000, fill = `Species Group`)) +
    geom_line(data = tci_data,
              aes(x = Year, y = TCI), colour = "black", linewidth = 1) +
    geom_line(data = tci_data,
              aes(x = Year, y = 2*TCI), colour = "red", linewidth = 1) +
    geom_line(data = tci_data,
              aes(x = Year, y = TCI_temperate), colour = "black", linewidth = 1, linetype = 2) +
    geom_line(data = tci_data,
              aes(x = Year, y = 2*TCI_temperate), colour = "red", linewidth = 1, linetype = 2) +

    scale_linetype_discrete(labels = c("Arctic-Boreal", "Temperate")) +

    ggtitle(title, paste(FG, "Guild")) +
    theme_bw() +
    ylab("Nominal Catch (kt)") +
    xlab("") +

    theme(
      legend.position = "bottom",
      legend.box="vertical",
      legend.text = element_text(size = 10),
      legend.title = element_text(size = 11),
      axis.text.x = element_text(
        angle = 90,
        vjust = 0.5,
        hjust = 1,
        size = 10
      ),
      axis.text.y = element_text(size = 10),
      axis.title = element_text(size = 12)
    )
    guides(fill = guide_legend(reverse = TRUE))

  if(is.null(EPU)){
    p <- p + facet_wrap(~EPU, nrow = 2, scales = "free_y") +
      guides(linetype = guide_legend(position = "bottom"))
  }else if(EPU == "3Ps"){
    p <- p + guides(linetype = guide_legend(position = "bottom"))
  }

  p

}
