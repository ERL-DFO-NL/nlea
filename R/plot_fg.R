#' Plot RV Indices Trends of Fish Functional Groups (Biomass, Abundance)
#'
#' Creates a faceted plot of RV index trends for each functional group, with
#' confidence interval ribbons when the data contain them. Works with any
#' data frame of the right shape (e.g. `fg_scaled_biomass`, `fg_biomass`, `fg_abundance`).
#' Optionally includes both Engels and Campelen survey gears, or Campelen
#' only. A single functional group can be plotted with `fg_filter`.
#' For biomass data, `value` (and `low` / `high`, if present) are divided by
#' 1000 before plotting (tonnes to kilotonnes). Data count as biomass if
#' "biomass" appears in the name of the data object or in its y-axis label
#' attribute. Other data, such as abundance, are not rescaled.
#'
#' @param data Data frame (required) with columns `series`, `year`, `fg` and
#'   `value`. Optional columns: `gear` (used for Engels/Campelen handling) and
#'   `low` / `high` (confidence intervals; skipped if absent or all `NA`).
#'   Axis labels are taken from the data's attributes (see `xlab`, `ylab`).
#' @param series_name Character. A single survey series code, e.g.
#'   `"2J3K_Fall"`.
#' @param fg_filter Optional character vector of functional groups to plot
#'   (e.g. `"Piscivore"`). If `NULL` (default), all groups are plotted.
#'   `"Shellfish"` and `"Finfish"` share one combined panel.
#' @param exclude_fg Optional character vector of functional groups to leave
#'   out (e.g. `c("Total Abundance", "Finfish")`). Applied after `fg_filter`.
#' @param colours Named character vector of colours, one per functional group.
#'   If `NULL` (default), a standard colour scheme is used that also includes
#'   `"Total Biomass"`, and `"Finfish"`. A custom vector
#'   must be named with the functional groups, including `"Finfish"` if you
#'   want that panel.
#' @param min_year Numeric. Earliest year to include. Only applied when
#'   `campelen_only = TRUE`. Defaults to 1995.
#' @param campelen_only Logical. If `TRUE` (default), uses Campelen gear only
#'   (plus rows with no gear, such as totals). If `FALSE`, includes both
#'   Engels (scaled) and Campelen, with a vertical line marking the gear
#'   change (1995 for Fall series, 1996 for Spring series). Ignored for gear
#'   filtering if `data` has no `gear` column.
#' @param x_break_by Numeric. Spacing (in years) between x-axis breaks.
#'   Defaults to 2.
#' @param xlab,ylab Optional character. Axis labels. If `NULL` (default), the
#'   label is read from the data's `"xlab"` / `"ylab"` attribute. If that is
#'   also missing, the x label is dropped and the y label is `"Value"`.
#' @param title Optional character. Plot title. If `NULL`, a title is built
#'   from the series code and the functional groups plotted.
#'
#' @return A ggplot object showing faceted trends.
#'
#' @examples
#' \dontrun{
#'   plot_fg(fg_scaled_biomass, "2H_Fall", divide_by = 1000)
#'   plot_fg(fg_abundance, "2H_Fall", campelen_only = FALSE)
#'   fg_abundance |> plot_fg("2H_Fall", fg_filter = "Piscivore")
#' }
#'
#' @importFrom dplyr filter mutate arrange group_by summarise ungroup
#'   bind_rows
#' @importFrom ggplot2 ggplot aes geom_ribbon geom_linerange geom_line
#'   geom_point geom_text facet_wrap scale_x_continuous scale_y_continuous
#'   scale_colour_manual scale_fill_manual labs ggtitle theme
#'   element_text expansion geom_vline
#' @export
plot_fg <- function(
    data,
    series_name,
    fg_filter = NULL,
    exclude_fg = NULL,
    colours = NULL,
    min_year = 1995,
    campelen_only = TRUE,
    x_break_by = 2,
    xlab = NULL,
    ylab = NULL,
    title = NULL) {

  if (missing(data)) {
    stop("`data` must be supplied, e.g. plot_fg(fg_abundance, \"2J3K_Fall\").")
  }
  if (length(series_name) != 1) {
    stop("`series_name` must be a single series, e.g. plot_fg(data, \"2J3K_Fall\").")
  }
  missing_cols <- setdiff(c("series", "year", "fg", "value"), names(data))
  if (length(missing_cols) > 0) {
    stop("`data` is missing required column(s): ",
         paste(missing_cols, collapse = ", "))
  }


  # Is this biomass data? Capture the name of the data object
  data_name <- paste(deparse(substitute(data)), collapse = " ")

  # Axis labels from data attributes. Read these FIRST: dplyr verbs such as
  # bind_rows() can drop attributes, so they must be captured up front.
  get_attr <- function(x, candidates) {
    for (nm in candidates) {
      val <- attr(x, nm, exact = TRUE)
      if (!is.null(val)) return(val)
    }
    NULL
  }

  data_ylab <- get_attr(data, c("ylab", "y_label", "ylabel"))
  is_biomass <- grepl("biomass", paste(c(data_name, data_ylab), collapse = " "),
                      ignore.case = TRUE)

  if (is.null(xlab)) xlab <- get_attr(data, c("xlab", "x_label", "xlabel"))
  if (is.null(ylab)) ylab <- get_attr(data, c("ylab", "y_label", "ylabel"))
  if (is.null(ylab)) ylab <- "Value"

  has_gear <- "gear" %in% names(data)

  # Abundance data (detected from the y label): by default leave out the
  # total panel and Finfish (which also removes the Shellfish & Finfish
  # panel). Override with exclude_fg = character(0) to keep everything.
  if (is.null(exclude_fg) &&
      grepl("abund", paste(ylab, collapse = " "), ignore.case = TRUE)) {
    exclude_fg <- c("Total Biomass", "Finfish")
  }

  if (is.null(colours)) {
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
    names(colours) <- c("Small Benthivore", "Medium Benthivore", "Large Benthivore",
                        "Piscivore", "PlankPiscivore", "Planktivores", "Shellfish",
                        "Total Biomass", "Finfish")
  }

  # Filter for series
  dat.facet <- data |>
    dplyr::filter(series %in% series_name)
  if (nrow(dat.facet) == 0) {
    stop("No rows found for series '", series_name, "'.")
  }

  # Only use CIs if both columns exist and contain something
  has_ci <- all(c("low", "high") %in% names(dat.facet)) &&
    any(!is.na(dat.facet$low)) && any(!is.na(dat.facet$high))


  # Biomass only: convert tonnes -> kilotonnes
  if (is_biomass) {
    dat.facet <- dat.facet |>
      dplyr::mutate(value = value / 1000)
    if (has_ci) {
      dat.facet <- dat.facet |>
        dplyr::mutate(low = low / 1000, high = high / 1000)
    }
  }

  # Conditionally filter for Campelen only
  # Note: totals have NA gear, so we need to allow that
  if (campelen_only) {
    if (has_gear) {
      dat.facet <- dat.facet |>
        dplyr::filter((gear == "Campelen" | is.na(gear)), year >= min_year)
    } else {
      dat.facet <- dat.facet |>
        dplyr::filter(year >= min_year)
    }
  }

  # Finfish = sum of all non-Shellfish, non-total groups
  # No CI is computed for Finfish: summing group bounds is not a valid CI.

  sum_or_na <- function(x) if (all(is.na(x))) NA_real_ else sum(x, na.rm = TRUE)

  dat.fin <- dat.facet |>
    dplyr::filter(!(fg %in% c("Shellfish", "Total Biomass"))) |>
    dplyr::group_by(series, year) |>
    dplyr::summarise(
      value = sum_or_na(value),
      .groups = "drop"
    ) |>
    dplyr::mutate(
      low  = NA_real_,
      high = NA_real_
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

  # Option to plot selected fg only
  if (!is.null(fg_filter)) {
    bad <- setdiff(fg_filter, names(colours))
    if (length(bad) > 0) {
      stop("Unknown functional group(s): ", paste(bad, collapse = ", "),
           ". Choose from: ", paste(names(colours), collapse = ", "))
    }
    dat.base <- dat.base |>
      dplyr::filter(as.character(fg) %in% fg_filter)
  }

  # Optionally drop groups (e.g. Total Biomass, Finfish)
  if (!is.null(exclude_fg)) {
    dat.base <- dat.base |>
      dplyr::filter(!(as.character(fg) %in% exclude_fg))
  }

  # Combined Shellfish & Finfish panel
  # Only built when both groups are present
  has_combined <- all(c("Shellfish", "Finfish") %in% as.character(dat.base$fg))
  dat.combined <- dat.base |>
    dplyr::filter(has_combined, fg %in% c("Shellfish", "Finfish")) |>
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

  # Ribbons (multiple years) and single-year points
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
  legend_labels <- dplyr::filter(legend_labels, fg %in% dat.combined$fg)

  # In-panel legend position: top left by default, top right when Engels included
  legend_x     <- if (campelen_only) -Inf else Inf
  legend_hjust <- if (campelen_only) -0.1 else 1.1

  # Title
  plot_title <- if (!is.null(title)) {
    title
  } else {
    paste0(
      gsub("_", " ", series_name),
      " - ",
      if (is.null(fg_filter)) "All Functional Groups" else paste(fg_filter, collapse = ", "),
      if (campelen_only && has_gear) " (Campelen only)" else ""
    )
  }

  # Gear change line (only meaningful when Engels years are shown)
  gear_change <- if (grepl("Fall", series_name)) {
    1995
  } else if (grepl("Spring", series_name)) {
    1996
  } else {
    NA_real_
  }

  # Build the plot
  p <- ggplot2::ggplot(dat.sum, ggplot2::aes(x = year, y = value))

  # Confidence intervals: only if the data have them
  if (has_ci) {
    p <- p +
      ggplot2::geom_ribbon(
        data = dplyr::filter(dat.ribbon, facet_group != "Shellfish & Finfish"),
        ggplot2::aes(ymin = low, ymax = high,
                     fill = fg,
                     group = interaction(fg, year_group)),
        alpha = 0.25
      ) +
      ggplot2::geom_linerange(
        data = dplyr::filter(dat.single, facet_group != "Shellfish & Finfish"),
        ggplot2::aes(ymin = low, ymax = high, color = fg),
        alpha = 0.25,
        linewidth = 2
      )
  }

  p <- p +
    ggplot2::geom_line(ggplot2::aes(color = fg), alpha = 0.6, linewidth = 0.8) +
    ggplot2::geom_point(ggplot2::aes(color = fg), size = 1.6, alpha = 0.8) +
    ggplot2::facet_wrap(~ facet_group, scales = "free_y", ncol = 3) +
    ggplot2::scale_x_continuous(
      breaks = seq(min(dat.sum$year, na.rm = TRUE),
                   max(dat.sum$year, na.rm = TRUE), by = x_break_by)
    ) +
    ggplot2::scale_y_continuous(
      limits = c(0, NA),
      expand = ggplot2::expansion(mult = c(0, 0.08))
    ) +
    ggplot2::scale_color_manual(values = colours, drop = FALSE) +
    ggplot2::scale_fill_manual(values = colours, drop = FALSE) +
    ggplot2::labs(x = xlab, y = ylab) +
    ggplot2::ggtitle(plot_title) +
    ggplot2::theme_bw() +
    ggplot2::theme(
      legend.position = "none",
      axis.text.x = ggplot2::element_text(angle = 90, vjust = 0.5, hjust = 1)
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
  if (!campelen_only && has_gear && !is.na(gear_change)) {
    p <- p + ggplot2::geom_vline(xintercept = gear_change,
                                 linetype = "solid", colour = "grey40", linewidth = 0.5)
  }

  p
}
