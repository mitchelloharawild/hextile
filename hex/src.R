# Draws the hextile hex sticker. Run from the package root.

out_file <- "hex/hextile.svg"

# ---- Canvas and palette ------------------------------------------------------

R <- 300               # centre to outer corner
band <- 20             # border thickness, as vecrep
R_inner <- R - band / cos(pi / 6)
r <- 58                # tile centre to corner
gap <- 7               # white between tiles

# ggplot2::theme_grey(): grey92 panel, white grid lines, grey30 text
pal <- list(panel = "#EBEBEB", grid = "#FFFFFF", ink = "#4D4D4D")

# ---- Wordmark ----------------------------------------------------------------

# Lexend SemiBold at 64px, one outline per letter with overlaps removed, so no
# font is needed. Each is centred on x = 0 with its baseline on y = 0.
ascender <- 47.36
glyphs <- c(
  h = paste0(
    "M-15.56 0H-6.47V-20.35Q-6.47 -21.72 -5.94 -22.87Q-5.4 -24.02 -4.46 -24.91Q-3.51 ",
    "-25.8 -2.22 -26.29Q-0.93 -26.77 0.62 -26.77Q2.54 -26.85 3.86 -26.12Q5.19 -25.39 ",
    "5.83 -23.87Q6.47 -22.34 6.47 -20.03V0H15.56V-20.73Q15.56 -25.3 14.24 -28.39Q12.92 ",
    "-31.47 10.31 -33.01Q7.7 -34.55 3.86 -34.55Q1.1 -34.55 -1.46 -33.41Q-4.02 -32.26 ",
    "-5.86 -30.37Q-6.26 -29.97 -6.6 -29.55V-47.36H-15.56Z"
  ),
  e = paste0(
    "M1.76 0.64Q4.1 0.64 6.46 0.06Q8.83 -0.53 11.06 -1.63Q13.29 -2.73 15.15 -4.39L10.81 ",
    "-10.51Q8.68 -8.76 6.84 -8.06Q4.99 -7.37 2.72 -7.37Q-0.55 -7.37 -2.95 -8.6Q-5.35 ",
    "-9.83 -6.64 -12.09Q-7.38 -13.38 -7.69 -14.93H16.45L16.51 -17.7Q16.6 -21.34 15.46 ",
    "-24.43Q14.31 -27.52 12.17 -29.78Q10.03 -32.05 7.1 -33.32Q4.17 -34.59 0.71 ",
    "-34.59Q-3.03 -34.59 -6.2 -33.28Q-9.37 -31.97 -11.66 -29.57Q-13.96 -27.17 -15.24 ",
    "-23.9Q-16.52 -20.64 -16.52 -16.72Q-16.52 -11.66 -14.23 -7.75Q-11.95 -3.85 -7.84 ",
    "-1.61Q-3.73 0.64 1.76 0.64ZM-7.61 -20.5Q-7.36 -21.61 -6.92 -22.53Q-5.92 -24.62 ",
    "-3.97 -25.72Q-2.03 -26.82 0.81 -26.82Q2.71 -26.82 4.27 -26.03Q5.82 -25.25 6.8 ",
    "-23.87Q7.78 -22.49 7.9 -20.73V-20.5H-7.61Z"
  ),
  x = paste0(
    "M6.99 0H17.84L5.28 -17.16L17.01 -33.85H6.31L0.53 -23.7L-6.65 -33.85H-17.65L-5.25 ",
    "-17.2L-17.84 0H-7.14L-0.48 -10.63Z"
  ),
  t = paste0(
    "M-4.86 0H4.22V-25.71H11.19V-33.85H4.22V-42.45H-4.86V-33.85H-11.19V-25.71H-4.86Z"
  ),
  i = paste0(
    "M-4.49 0H4.59V-33.85H-4.49ZM0 -40.8Q2.57 -40.8 4.07 -42.18Q5.56 -43.55 5.56 ",
    "-45.73Q5.56 -48.09 4.1 -49.38Q2.63 -50.66 0 -50.66Q-2.57 -50.66 -4.07 ",
    "-49.29Q-5.56 -47.91 -5.56 -45.73Q-5.56 -43.37 -4.1 -42.09Q-2.63 -40.8 0 -40.8Z"
  ),
  l = "M-4.54 0H4.54V-47.36H-4.54Z"
)

# ---- Tiling ------------------------------------------------------------------

# Pointy-top tiles as hextile() draws them: odd rows shift half a tile right.
# The grid is raised half a row so "hex" (row 0) over "tile" (row 1) is centred.
w <- r * sqrt(3)
tiles <- expand.grid(col = -4:4, row = -4:4)
tiles$x <- tiles$col * w + ifelse(tiles$row %% 2 == 1, w / 2, 0)
tiles$y <- tiles$row * 1.5 * r - 0.75 * r
tiles$letter <- NA_character_
word <- data.frame(
  col = c(-1, 0, 1, -2, -1, 0, 1),
  row = c(0, 0, 0, 1, 1, 1, 1),
  letter = strsplit("hextile", "")[[1]]
)
tiles$letter[match(paste(word$col, word$row), paste(tiles$col, tiles$row))] <- word$letter

# ---- SVG helpers -------------------------------------------------------------

fmt <- function(v) sub("\\.?0+$", "", sprintf("%.2f", v))
corners <- function(cx, cy, r) {
  a <- seq(0, 300, by = 60) * pi / 180
  paste0(fmt(cx + r * sin(a)), ",", fmt(cy - r * cos(a)), collapse = " ")
}
polygon <- function(points, fill) sprintf('<polygon points="%s" fill="%s"/>', points, fill)

# ---- Sticker -----------------------------------------------------------------

r_tile <- r - gap / 2 / cos(pi / 6)
tile_svg <- mapply(corners, tiles$x, tiles$y, r_tile) |>
  polygon(ifelse(is.na(tiles$letter), pal$panel, pal$ink))
lettered <- tiles[!is.na(tiles$letter), ]
letter_svg <- sprintf('<path transform="translate(%s %s)" d="%s"/>',
                      fmt(lettered$x), fmt(lettered$y + ascender / 2), glyphs[lettered$letter])

outer <- corners(0, 0, R)
inner <- corners(0, 0, R_inner)
inner_rev <- paste(rev(strsplit(inner, " ")[[1]]), collapse = " ")
svg <- paste0(
  '<svg xmlns="http://www.w3.org/2000/svg" viewBox="-260 -300 520 600" role="img" aria-label="hextile hex sticker">',
  sprintf('<defs><clipPath id="hex"><polygon points="%s"/></clipPath></defs>', inner),
  polygon(outer, pal$grid),
  sprintf('<g clip-path="url(#hex)">%s</g>', paste(tile_svg, collapse = "")),
  sprintf('<g fill="%s">%s</g>', pal$grid, paste(letter_svg, collapse = "")),
  sprintf('<path d="M%s Z M%s Z" fill="%s" fill-rule="evenodd"/>', outer, inner_rev, pal$ink),
  "</svg>"
)
writeLines(svg, out_file)
