#' Plot Biomass by Functional Group with Confidence Intervals
#'
#' Creates a faceted plot of RV biomass trends for each functional group,
#' with confidence interval ribbons. Optionally includes both Engels and
#' Campelen survey gears, or Campelen only. A single functional group can be
#' plotted with `fg_filter`.
#'
#' @param series_name Character. A single survey series code, e.g.
#'   `"2J3K_Fall"`.
#' @param data Data frame with columns `series`, `gear`, `year`, `fg`, `value`,
#'   `low` and `high`. Defaults to `fg_scaled_biomass`.
#' @param fg_filter Optional character vector of functional groups to plot
#'   (e.g. `"Piscivore"`). If `NULL` (default), all groups are plotted.
#'   `"Shellfish"` and `"Finfish"` share one combined panel.
#' @param colours Named character vector of colours, one per functional group.
#'   If `NULL` (default), a standard colour scheme is used that also includes
#'   `"Total Biomass"` and `"Finfish"`. A custom vector must be named with the
#'   functional groups, including `"Finfish"` if you want that panel.
#' @param min_year Numeric. Earliest year to include. Only applied when
#'   `campelen_only = TRUE`; when `FALSE`, all years (including Engels) are
#'   plotted. Defaults to 1995.
#' @param campelen_only Logical. If `TRUE` (default), uses Campelen gear only
#'   (plus rows with no gear, such as Total Biomass). If `FALSE`, includes both
#'   Engels (scaled) and Campelen, with a vertical line marking the gear
#'   change (1995 for Fall series, 1996 for Spring series) and a y-axis label
#'   noting the biomass is scaled.
#' @param x_break_by Numeric. Spacing (in years) between x-axis breaks.
#'   Defaults to 2.
#' @param title Optional character. Plot title. If `NULL`, a title is built
#'   from the series code and the functional groups plotted.
#'
#' @return A ggplot object showing faceted biomass trends.
#'
#' @details
#' The function:
#' - Optionally filters for Campelen survey gear only (or includes Engels)
#' - Scales biomass values (and CIs) to thousand tonnes
#' - Calculates Finfish and Total Biomass values
#' - Groups single-year values and multi-year sequences for separate
#'   rendering (ribbons for ranges, points for single values)
#' - Shows all functional groups except Finfish (included as combined panel)
#'
#' @examples
#' \dontrun{
#'   plot_biomass("2H_Fall")
#'   plot_biomass("2H_Fall", campelen_only = FALSE)
#'   plot_biomass("2H_Fall", fg_filter = "Piscivore")
#' }
#'
#' @importFrom dplyr filter mutate arrange group_by summarise ungroup
#'   bind_rows
#' @importFrom magrittr %>%
#' @importFrom ggplot2 ggplot aes geom_ribbon geom_linerange geom_line
#'   geom_point geom_text facet_wrap scale_x_continuous scale_y_continuous
#'   scale_colour_manual scale_fill_manual labs ggtitle theme
#'   element_text expansion geom_vline
#' @export
plot_biomass <- function(
    series_name,
    data = fg_scaled_biomass,
    fg_filter = NULL,
    colours = NULL,
    min_year = 1995,
    campelen_only = TRUE,
    x_break_by = 2,
    title = NULL) {

  if (length(series_name) != 1) {
    stop("`series_name` must be a single series, e.g. plot_biomass(\"2J3K_Fall\").")
  }

  if(is.null(colours)){
    colours <- c(
      "#88CCEE",  # light blue  SM BEN
      "#44AA99",  # teal        MED BEN
      "#117733",  # green       LG BEN
      "#332288",  # dark blue   PISC
      "#D55E00",  # orange      PLANKPISC
      "#FFC125",  # mustard     PLANKTIVORES
      "#AA4499",  # purple      SHELLFISH
      "black",    # black       TOTAL BIOMASS
      "#0000FF"   # blue        FINFISH
    )
    names(colours) <- c("Small Benthivore","Medium Benthivore","Large Benthivore",
                     "Piscivore","PlankPiscivore","Planktivores","Shellfish",
                     "Total Biomass", "Finfish")
  }

  # Filter for series
  dat.facet <- data |>
    dplyr::filter(series %in% series_name)%>%
    dplyr::mutate(
      value = value / 1000,
      low = low / 1000,
      high = high / 1000
    )%>%
    dplyr::arrange(year, series, fg)

  # Conditionally filter for Campelen only
  # Note: Total Biomass has NA gear, so we need to allow that
  if(campelen_only){
    dat.facet <- dat.facet |>
      dplyr::filter((gear == "Campelen" | is.na(gear)), year >= min_year)
  }

  # Calculate Finfish as sum of all non-Shellfish, non-Total Biomass groups
  dat.fin <- dat.facet |>
    dplyr::filter(!(fg %in% c("Shellfish", "Total Biomass"))) |>
    dplyr::group_by(series, year) |>
    dplyr::summarise(
      value = {
        vals <- value
        if(all(is.na(vals))) NA_real_ else sum(vals, na.rm = TRUE)
      },
      low = {
        vals <- low
        if(all(is.na(vals))) NA_real_ else sum(vals, na.rm = TRUE)
      },
      high = {
        vals <- high
        if(all(is.na(vals))) NA_real_ else sum(vals, na.rm = TRUE)
      },
      .groups = "drop"
    ) |>
    dplyr::mutate(
      fg = factor("Finfish", levels = names(colours)),
      gear = NA_character_
    )

  # Combine with original data
  dat.facet <- dplyr::bind_rows(dat.facet, dat.fin)

  # Assign each fg to its own facet group
  dat.base <- dat.facet |>
    dplyr::filter(as.character(fg) %in% names(colours)) |>
    dplyr::mutate(
      fg = factor(as.character(fg), levels = names(colours)),
      facet_group = as.character(fg)
    )

  # Create option to plot single fg rather than all fg facet
  if (!is.null(fg_filter)) {
    bad <- setdiff(fg_filter, names(colours))
    if (length(bad) > 0) {
      stop("Unknown functional group(s): ", paste(bad, collapse = ", "),
           ". Choose from: ", paste(names(colours), collapse = ", "))
    }
    dat.base <- dat.base |>
      dplyr::filter(as.character(fg) %in% fg_filter)
  }

  # Create combined Shellfish & Finfish panel
  dat.combined <- dat.base |>
    dplyr::filter(fg %in% c("Shellfish", "Finfish")) |>
    dplyr::mutate(facet_group = "Shellfish & Finfish")

  # Build facet order and combine
  facet_levels <- names(colours)
  facet_levels[facet_levels == "Finfish"] <- "Shellfish & Finfish"

  dat.sum <- dplyr::bind_rows(dat.base, dat.combined) |>
    dplyr::mutate(facet_group = factor(facet_group, levels = facet_levels)) |>
    dplyr::filter(facet_group != "Finfish")

  # Identify year groups for consecutive vs single years
  dat.sum <- dat.sum |>
    dplyr::arrange(facet_group, fg, year) |>
    dplyr::group_by(facet_group, fg) |>
    dplyr::mutate(
      has_data = !is.na(value),
      year_group = cumsum(
        has_data & (is.na(dplyr::lag(has_data, default = FALSE)) |
                    !dplyr::lag(has_data, default = FALSE))
      )
    ) |>
    dplyr::ungroup()

  # Separate into ribbons (multiple years) and single-year points
  dat.ribbon <- dat.sum |>
    dplyr::filter(has_data) |>
    dplyr::group_by(facet_group, fg, year_group) |>
    dplyr::filter(dplyr::n() > 1) |>
    dplyr::ungroup()

  dat.single <- dat.sum |>
    dplyr::filter(has_data) |>
    dplyr::group_by(facet_group, fg, year_group) |>
    dplyr::filter(dplyr::n() == 1) |>
    dplyr::ungroup()

  # In-panel legend labels for Shellfish & Finfish facet
  legend_labels <- data.frame(
    facet_group = factor("Shellfish & Finfish", levels = levels(dat.sum$facet_group)),
    fg = factor(c("Shellfish", "Finfish"), levels = names(colours)),
    label = c("Shellfish", "Finfish")
  )

  # In-panel legend position: top left by default, top right when Engels included
  legend_x     <- if (campelen_only) -Inf else Inf
  legend_hjust <- if (campelen_only) -0.1 else 1.1

  # keep only labels for groups actually being plotted
  legend_labels <- dplyr::filter(legend_labels, fg %in% dat.sum$fg)

  # Plot title "Campelen only"
  plot_title <- if (!is.null(title)) {
    title
  } else {
    paste0(
      gsub("_", " ", series_name),
      " - All Functional Groups",
      if (campelen_only) " (Campelen only)" else ""
    )
  }

  # Y axis labelled as scaled if campelen_only = FALSE, as Engels years are scaled
  y_lab <- if (campelen_only) {
    "RV Biomass \n(thousand tonnes)"
  } else {
    "RV Scaled Biomass \n(thousand tonnes)"
  }

  # Vertical line for gear change if campelen_only = FALSE
  gear_change <- if (grepl("Fall", series_name)) {
    1995
  } else if (grepl("Spring", series_name)) {
    1996
  } else {
    NA_real_
  }

  # Create the plot
  p <- ggplot2::ggplot(dat.sum, ggplot2::aes(x = year, y = value))+
    # Confidence interval ribbons (not in combined panel)
    ggplot2::geom_ribbon(
      data = dplyr::filter(dat.ribbon, facet_group != "Shellfish & Finfish"),
      ggplot2::aes(ymin = low, ymax = high,
                   fill = fg,
                   group = interaction(fg, year_group)),
      alpha = 0.25
    )+
    # Confidence interval error bars for single years
    ggplot2::geom_linerange(
      data = dplyr::filter(dat.single, facet_group != "Shellfish & Finfish"),
      ggplot2::aes(ymin = low, ymax = high, color = fg),
      alpha = 0.25,
      linewidth = 2
    )+
    # Connect points with lines
    ggplot2::geom_line(ggplot2::aes(color = fg), alpha = 0.6, linewidth = 0.8)+
    ggplot2::geom_point(ggplot2::aes(color = fg), size = 1.6, alpha = 0.8)+
    # Facets
    ggplot2::facet_wrap(~ facet_group, scales = "free_y", ncol = 3)+
    # Scales and labels
    ggplot2::scale_x_continuous(
      breaks = seq(min(dat.sum$year, na.rm = TRUE),
                   max(dat.sum$year, na.rm = TRUE), by = 2)
    )+
    ggplot2::scale_y_continuous(
      limits = c(0, NA),
      expand = ggplot2::expansion(mult = c(0, 0.08))
    )+
    ggplot2::scale_color_manual(values = colours, drop = FALSE)+
    ggplot2::scale_fill_manual(values = colours, drop = FALSE)+
    ggplot2::labs(
      y = y_lab,
      x = NULL
    )+
    ggplot2::ggtitle(plot_title)+
    ggplot2::theme_bw()+
    ggplot2::theme(
      legend.position = "none",
      axis.text.x = ggplot2::element_text(
        angle = 90,
        vjust = 0.5,
        hjust = 1
      )
    )
  # In-panel legend for the Shellfish & Finfish facet (only if it is shown)
  if (nrow(legend_labels) > 0) {
    p <- p + ggplot2::geom_text(
      data = legend_labels,
      ggplot2::aes(x = legend_x, y = Inf, label = label, color = fg),
      hjust = legend_hjust,
      vjust = seq(1.5, by = 1.5, length.out = nrow(legend_labels)),
      size = 3,
      fontface = "bold",
      inherit.aes = FALSE,
      show.legend = FALSE
    )
  }
  # Vertical line at the Engels -> Campelen gear change
  if (!campelen_only && !is.na(gear_change)) {
    p <- p + ggplot2::geom_vline(xintercept = gear_change,
                                 linetype = "solid", colour = "grey40", linewidth = 0.5)
  }

  p
}
