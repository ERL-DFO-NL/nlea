#' Plot a stacked bar chart time series of biomass composition by functional group
#'
#' Creates a stacked column plot showing the proportion of biomass made up by
#' each functional group over time for one survey series.
#'
#' Plots year against a proportial biomass by fg for one series
#'
#' @param series
#' @param data Data frame of composition data with columns `series`, `year`,
#'   `fg` and `prop`. Defaults to `composition_data`.
#' @param colours Named character vector of colours, one per functional group.
#'   Defaults to `col1`.
#' @param x_break_by Numeric. Spacing (in years) between x-axis breaks.
#'   Defaults to 2.
#' @param title Optional character. Plot title. If `NULL`, a friendly label is
#'   used where available, otherwise the raw series code.
#' @param legend_position Character. Legend position passed to `theme()`.
#'   Defaults to `"bottom"`.
#'
#' @return a ggplot object.
#' @export
#'
#' @examples


plot_composition <- function(series_name,
                             data = fg_scaled_biomass,
                             colours = col1,
                             x_break_by = 2,
                             title = NULL,
                             legend_position = "bottom") {

  series_labels <- c(
    "2H_Fall"    = "Div. 2H Fall",
    "2J3K_Fall"  = "Div. 2J3K Fall",
    "3LNO_Fall"  = "Div. 3LNO Fall",
    "3Ps_Spring" = "Div. 3Ps Spring"
  )

  if (length(series_name) != 1) {
    stop("`series_name` must be a single series, e.g. plot_composition(\"2J3K_Fall\").")
  }

  prepped <- data %>%
    dplyr::filter(gear == "Campelen", year >= 1995) %>%
    dplyr::filter(!(fg %in% c("Total Biomass", "Finfish"))) %>%
    dplyr::group_by(series, year) %>%
    dplyr::mutate(
      total_biomass = sum(value, na.rm = TRUE),
      prop = value / total_biomass
    ) %>%
    dplyr::ungroup() %>%
    dplyr::mutate(
      fg = factor(fg, levels = c("Small Benthivore", "Medium Benthivore", "Large Benthivore",
                                 "Piscivore", "PlankPiscivore", "Planktivores", "Shellfish"))
    )

  available <- unique(as.character(prepped$series))
  if (!series_name %in% available) {
    stop("Series '", series_name, "' not found. Available series: ",
         paste(available, collapse = ", "))
  }

  plot_data <- prepped %>% dplyr::filter(series == series_name)

  plot_title <- if (!is.null(title)) {
    title
  } else if (series_name %in% names(series_labels)) {
    series_labels[[series_name]]
  } else {
    series_name
  }

  ggplot(plot_data, aes(x = year, y = prop, fill = fg, colour = fg)) +
    geom_col(width = 1, position = position_stack(reverse = TRUE), alpha = 0.75) +
    scale_fill_manual(values = colours, breaks = rev(names(colours)), drop = FALSE) +
    scale_colour_manual(values = colours, breaks = rev(names(colours)), drop = FALSE) +
    scale_y_continuous(labels = scales::percent, limits = c(0, 1.01), expand = c(0, 0)) +
    scale_x_continuous(
      breaks = seq(min(plot_data$year, na.rm = TRUE),
                   max(plot_data$year, na.rm = TRUE),
                   by = x_break_by),
      expand = c(0, 0)
    ) +
    labs(title = plot_title, x = NULL, y = "Proportion of Biomass",
         fill = "Functional Group", colour = "Functional Group") +
    theme(
      plot.title = element_text(size = 13, face = "bold"),
      axis.text.x = element_text(angle = 90, vjust = 0.5, hjust = 1, size = 10),
      axis.text.y = element_text(size = 10),
      axis.title = element_text(size = 12),
      legend.text = element_text(size = 10),
      legend.title = element_text(size = 11),
      legend.position = legend_position
    )
}

