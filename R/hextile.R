globalVariables(c("id", "vertices", "x", "y"))

#' Generate a hexagon tiling graphic
#'
#' Fills a rectangular canvas with a grid of hexagons that are correctly sized
#' for hexagon stickers standard dimensions (5.08 cm circumdiameter,
#' <https://sticker.how/>).
#'
#' @param path File path and file type for the hexagon tiling graphic.
#' @param width_cm Numeric. Plot width in centimetres. Default `42`.
#' @param height_cm Numeric. Plot height in centimetres. Default `29.7`.
#' @param hex_fill Character. Fill colour for hexagons. Default `"#EAEAEA"`.
#' @param hex_border Character. Border colour for hexagons. Default `"#FFFFFF"`.
#' @param line_width_cm Numeric. Border linewidth in cm. Default `0.05`.
#' @param offset_x Numeric. Horizontal nudge of the grid relative to the
#'   auto-centred position (cm).
#' @param offset_y Numeric. Vertical nudge of the grid relative to the
#'   auto-centred position (cm).
#'
#' @return A [ggplot2::ggplot] object (invisibly), with the side-effect of
#'   writing `file` to disk.
#'
#' @examples
#' # A3 Grey theme hextile graphic
#' hextile(
#'   # path = "hextile.pdf",
#'   width_cm = 42, height_cm = 29.7
#' )
#'
#' # A4 landscape in blue
#' hextile(
#'   # path = "hextile_blue.pdf",
#'   width_cm = 29.7, height_cm = 21,
#'   hex_fill = "#2D6A9F"
#' )
#' 
#' @importFrom ggplot2 ggplot aes geom_polygon coord_equal theme_void theme element_rect ggsave
#' @importFrom dplyr mutate if_else select row_number tibble
#' @importFrom tidyr expand_grid unnest
#' @importFrom purrr pmap
#' 
#' @export
hextile <- function(
  path = NULL,
  width_cm   = 42,
  height_cm  = 29.7,
  hex_fill   = "#EAEAEA",
  hex_border = "#FFFFFF",
  line_width_cm    = 0.1,
  offset_x   = 0,
  offset_y   = 2
) {

  # --- Sticker standard -------------------------------------------------------
  hex_h <- 5.08

  # --- Derived geometry -------------------------------------------------------
  hex_w       <- hex_h * sqrt(3) / 2   # flat-to-flat width for pointy-top hex
  r           <- hex_h / 2             # circumradius
  col_spacing <- hex_w
  row_spacing <- r * 3 / 2

  # Add 2 extra columns & rows so hexes bleed past every edge for clean clipping
  nx <- ceiling(width_cm / col_spacing) + 2
  ny <- ceiling(height_cm / row_spacing) + 2

  # --- Generate hex centres ---------------------------------------------------
  centres <- expand_grid(col = 0:(nx - 1), row = 0:(ny - 1)) |>
    mutate(
      x = col * col_spacing + if_else(row %% 2 == 1, col_spacing / 2, 0),
      y = row * row_spacing
    )

  x_shift <- (width_cm - (nx - 1) * col_spacing) / 2
  y_shift <- (height_cm - (max(centres$y) + min(centres$y))) / 2

  centres <- centres |>
    mutate(x = x + x_shift + offset_x, y = y + y_shift + offset_y)

  # --- Pointy-top hexagon vertices --------------------------------------------
  hex_vertices <- function(cx, cy, r) {
    angles <- seq(30, 330, by = 60) * pi / 180
    tibble(x = cx + r * cos(angles), y = cy + r * sin(angles))
  }

  hexagons <- centres |>
    mutate(
      id       = row_number(),
      vertices = pmap(list(x, y), \(x, y) hex_vertices(x, y, r))
    ) |>
    select(id, vertices) |>
    unnest(vertices)

  # --- Plot -------------------------------------------------------------------
  p <- ggplot(hexagons, aes(x, y, group = id)) +
    geom_polygon(fill = hex_fill, colour = hex_border, linewidth = line_width_cm / 0.075) +
    coord_equal(xlim = c(0, width_cm), ylim = c(0, height_cm), expand = FALSE) +
    theme_void() +
    theme(plot.background = element_rect(fill = hex_fill, colour = NA))

  if (is.null(path)) return(p)

  ggsave(path, plot = p, width = width_cm, height = height_cm, units = "cm")

  invisible(p)
}
