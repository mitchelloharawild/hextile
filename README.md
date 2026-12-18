
<!-- README.md is generated from README.Rmd. Please edit that file -->

# hextile <a href="https://pkg.mitchelloharawild.com/hextile/"><img src="man/figures/logo.svg" align="right" height="139" style="height: 139px; width: auto;" alt="hextile website" /></a>

<!-- badges: start -->

[![R-CMD-check](https://github.com/mitchelloharawild/hextile/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/mitchelloharawild/hextile/actions/workflows/R-CMD-check.yaml)
<!-- badges: end -->

The `hextile()` function generates print-ready hex tiling graphics, with
hexagons sized exactly to the [standard hex sticker
dimensions](https://sticker.how/) (5.08 cm tip-to-tip). Perfect for
exactly positioning your hex sticker collection on your laptop lid,
wallpaper, or wherever else you want to show off your hex stickers.

<figure>
<img src="man/figures/laptop.jpg"
alt="A laptop with a hextile skin, ready for hexagon stickers." />
<figcaption aria-hidden="true">A laptop with a hextile skin, ready for
hexagon stickers.</figcaption>
</figure>

## Installation

``` r
# install.packages("pak")
pak::pak("mitchelloharawild/hextile")
```

## Usage

`hextile()` fills a rectangular canvas with correctly-spaced hexagons
and saves it directly to a file. The output format is inferred from the
file extension (`.pdf`, `.png`, `.svg`, etc.).

``` r
library(hextile)

# A3 landscape hex tile
# Defaults to light grey, exactly like ggplot2::theme_grey()
hextile(
  # path      = "hextile_a3.pdf",
  width_cm  = 42,
  height_cm = 29.7
)
```

<img src="man/figures/README-example-1.png" alt="" width="100%" />

## Printing

For printing, always export as PDF - it is a vector format that scales
without quality loss and is universally accepted by print services.

**Print to scale**

For the hexagons to be the correct size, the PDF must be printed at the
exact same scale as the file.

**Bleed areas**

Professional print services often require ‘bleed areas’ to account for
slight misalignments in cutting. Ask your printer if they require bleed,
and if so, how much - then add that to the output dimensions you pass to
`hextile()`.

``` r
hextile(
  path      = "hextile_a4_bleed.pdf",
  width_cm  = 21.6,   # 210 mm + 3 mm each side
  height_cm = 30.3    # 297 mm + 3 mm each side
)
```

Submit the file at this larger size and tell the printer that it
includes the 3mm bleed area and that the trim size is standard A4.

**Print media**

For a laptop skin, it is important to choose a print medium that is
durable, has good colour reproduction, and can be cut to fit the laptop
lid. A wear resistant vinyl sticker is ideal for this purpose, as it can
be easily applied and removed without damaging the laptop surface.
