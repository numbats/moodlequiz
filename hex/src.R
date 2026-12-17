# Draws the moodlequiz hex sticker. Run from the package root.

out_file <- "hex/moodlequiz.svg"

# ---- Canvas and palette ------------------------------------------------------

W <- 520; H <- 600
CX <- 260; CY <- 300; R <- 292

pal <- list(
  bg = "#f98012", ink = "#2b2e35", yarn = "#f6efe4", twist = "#d8c6aa",
  cap = "#1b1b1b", cap_edge = "#000000", skull = "#3a3a3a"
)

# ---- SVG helpers -------------------------------------------------------------

fmt <- function(v) sub("\\.?0+$", "", sprintf("%.2f", v))
pt <- function(x, y) paste0(fmt(x), ",", fmt(y))
corners <- function(r) {
  a <- (0:6) * pi / 3
  list(x = CX + r * sin(a), y = CY - r * cos(a))
}
hexagon <- function(r = R) {
  k <- corners(r)
  paste(pt(k$x[1:6], k$y[1:6]), collapse = " ")
}
group <- function(content, x = 0, y = 0, rot = 0) {
  sprintf('<g transform="translate(%s %s) rotate(%s)">%s</g>',
          fmt(x), fmt(y), fmt(rot), paste(content, collapse = ""))
}
path <- function(d, stroke, width, extra = "") {
  sprintf('<path d="%s" fill="none" stroke="%s" stroke-width="%s" stroke-linecap="round" stroke-linejoin="round"%s/>',
          d, stroke, fmt(width), extra)
}

# ---- Yarn m ------------------------------------------------------------------

# Two arches of radius r drawn with one strand; the thread leaves the right
# stem and runs into the ball of wool.
r <- 52; w <- 24
x0 <- 134; base <- 362; cy <- 258
x1 <- x0 + 2 * r; x2 <- x0 + 4 * r
m <- sprintf(paste(
  "M%s,%s L%s,%s A%s,%s 0 0 1 %s,%s L%s,%s L%s,%s",
  "A%s,%s 0 0 1 %s,%s L%s,%s C%s,%s %s,%s %s,%s"),
  x0, base, x0, cy, r, r, x1, cy, x1, base, x1, cy,
  r, r, x2, cy, x2, base, x2, base + 24, x2 + 28, base + 26, x2 + 50, base + 8)
yarn <- function(d, width) {
  c(path(d, pal$yarn, width),
    path(d, pal$twist, 2.5, ' stroke-dasharray="3 6"'))
}

# ---- Ball of wool and needles ------------------------------------------------

bcx <- x2 + 72; bcy <- base - 12; br <- 28
ball <- function() {
  k <- br / 100
  wraps <- data.frame(rx = c(104, 104, 104, 40, 62, 86), ry = c(38, 62, 84, 104, 104, 104),
                      rot = rep(c(-35, 20), each = 3))
  ellipses <- sprintf('<ellipse rx="%s" ry="%s" transform="rotate(%s)" fill="none" stroke="%s" stroke-width="2.5"/>',
                      fmt(wraps$rx * k), fmt(wraps$ry * k), wraps$rot, pal$twist)
  c(sprintf('<circle cx="%s" cy="%s" r="%s" fill="%s"/>', bcx, bcy, br, pal$yarn),
    sprintf('<clipPath id="ball"><circle cx="%s" cy="%s" r="%s"/></clipPath>', bcx, bcy, br - 2),
    sprintf('<g clip-path="url(#ball)">%s</g>', group(ellipses, bcx, bcy)))
}
needles <- function(cx = bcx + 2, cy = bcy - 6) {
  # Each needle runs from its knob end, just short of the knob, through the ball
  needle <- function(x1, y1, x2, y2, knob) {
    c(sprintf('<path d="M%s,%s L%s,%s" stroke="%s" stroke-width="6" stroke-linecap="round"/>',
              x1, y1, x2, y2, pal$ink),
      sprintf('<circle cx="%s" cy="%s" r="8" fill="%s"/>', knob[1], knob[2], pal$yarn))
  }
  c(needle(cx - 48, cy - 40, cx + 30, cy + 34, c(cx - 50, cy - 42)),
    needle(cx - 14, cy - 56, cx + 12, cy + 40, c(cx - 15, cy - 59)))
}

# ---- Mortarboard over the left arch ------------------------------------------

hx <- x0 + r; hy <- cy - r + 14; rot <- -12
cap <- c(
  sprintf('<path d="M-56,-6 L-52,-36 L52,-36 L56,-6 Q0,14 -56,-6 Z" fill="%s"/>', pal$skull),
  # The edge starts under the board so no seam shows between them
  sprintf('<polygon points="-118,-48 0,-25 118,-48 118,-40 0,-12 -118,-40" fill="%s"/>', pal$cap_edge),
  sprintf('<polygon points="0,-76 118,-48 0,-20 -118,-48" fill="%s"/>', pal$cap),
  sprintf('<path d="M0,-48 L-112,-48" stroke="%s" stroke-width="4" stroke-linecap="round"/>', pal$cap),
  sprintf('<ellipse cx="0" cy="-48" rx="8" ry="4.5" fill="%s"/>', pal$skull)
)

# The tassel hangs straight down from the board's left tip
th <- rot * pi / 180
tx <- hx - 112 * cos(th) + 48 * sin(th)
ty <- hy - 112 * sin(th) - 48 * cos(th)
tassel <- c(
  sprintf('<path d="M%s,%s L%s,%s" stroke="%s" stroke-width="4" stroke-linecap="round"/>',
          fmt(tx), fmt(ty), fmt(tx), fmt(ty + 52), pal$cap),
  sprintf('<rect x="%s" y="%s" width="12" height="9" rx="2" fill="%s"/>', fmt(tx - 6), fmt(ty + 48), pal$cap),
  sprintf('<path d="M%s L%s L%s L%s Z" fill="%s"/>',
          pt(tx - 6, ty + 56), pt(tx + 6, ty + 56), pt(tx + 11, ty + 92), pt(tx - 11, ty + 92), pal$cap)
)

# ---- Wordmark ----------------------------------------------------------------

# 5.86 em: advance width of "moodlequiz" in Lexend SemiBold
wordmark <- function(size = 56) {
  sprintf(paste0('<text x="%s" y="446" text-anchor="middle" font-family="Lexend, \'Helvetica Neue\', Arial, sans-serif" ',
                 'font-weight="600" font-size="%s" textLength="%s" lengthAdjust="spacingAndGlyphs" fill="%s">moodlequiz</text>'),
          CX, size, fmt(5.86 * size), pal$ink)
}

# ---- Border: a stitched line with a dash centred on every corner -------------

stitches <- function(r = R - 18, d = 9, period = 16) {
  n <- round(r / period)
  k <- corners(r)
  at <- function(i, j, t) c(k$x[i] + (k$x[j] - k$x[i]) * t, k$y[i] + (k$y[j] - k$y[i]) * t)
  d_seg <- character()
  for (i in 1:6) {
    prev <- if (i == 1) 6 else i - 1
    a <- at(i, prev, d / 2 / r); b <- at(i, i + 1, d / 2 / r)
    d_seg <- c(d_seg, sprintf("M%s L%s L%s", pt(a[1], a[2]), pt(k$x[i], k$y[i]), pt(b[1], b[2])))
    for (s in seq_len(n - 1)) {
      a <- at(i, i + 1, (s * r / n - d / 2) / r); b <- at(i, i + 1, (s * r / n + d / 2) / r)
      d_seg <- c(d_seg, sprintf("M%s L%s", pt(a[1], a[2]), pt(b[1], b[2])))
    }
  }
  path(paste(d_seg, collapse = " "), pal$yarn, 4)
}

# ---- Sticker -----------------------------------------------------------------

body <- c(needles(), yarn(m, w), ball(), group(cap, hx, hy, rot), tassel, wordmark())
svg <- paste0(
  sprintf('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 %s %s" role="img" aria-label="moodlequiz hex sticker">', W, H),
  sprintf('<defs><clipPath id="hex"><polygon points="%s"/></clipPath></defs>', hexagon()),
  sprintf('<polygon points="%s" fill="%s"/>', hexagon(), pal$bg),
  sprintf('<g clip-path="url(#hex)">%s</g>', paste(body, collapse = "")),
  sprintf('<polygon points="%s" fill="none" stroke="%s" stroke-width="12" stroke-linejoin="miter"/>', hexagon(), pal$ink),
  stitches(),
  "</svg>"
)
writeLines(svg, out_file)
