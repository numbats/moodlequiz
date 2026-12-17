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

# "moodlequiz" in Lexend SemiBold at 100px, as outlines so no font is needed
word <- paste0(
  "M 7,100 V 47.1 h 13.7 l 0.3,10.1 -2.1,0.4 q 1.1,-2.6 2.9,-4.7 1.8,-2.1 4.2,-3.6 ",
  "2.5,-1.5 5.2,-2.3 2.7,-0.9 5.4,-0.9 4.1,0 7.4,1.3 3.3,1.3 5.6,4.1 2.3,2.7 3.6,7.2 L ",
  "51,58.5 51.7,56.9 q 1.3,-2.4 3.3,-4.3 2,-2 4.5,-3.4 2.5,-1.5 5.2,-2.3 2.7,-0.8 ",
  "5.3,-0.8 6.2,0 10.3,2.5 4.1,2.4 6.1,7.3 2.1,4.9 2.1,12 V 100 H 74.3 V 68.9 q 0,-3.6 ",
  "-1,-5.9 -1,-2.3 -2.9,-3.4 -1.9,-1.2 -4.9,-1.2 -2.3,0 -4.3,0.8 -1.9,0.7 -3.4,2.1 ",
  "-1.4,1.3 -2.2,3.1 -0.8,1.8 -0.8,4 V 100 H 40.6 V 68.8 q 0,-3.3 -1.1,-5.6 -1,-2.4 ",
  "-2.9,-3.6 -1.9,-1.2 -4.7,-1.2 -2.3,0 -4.3,0.8 -1.9,0.7 -3.3,2.1 -1.4,1.3 -2.3,3.1 ",
  "-0.8,1.8 -0.8,3.9 V 100 Z m 119.6,1 q -8.1,0 -14.5,-3.5 -6.3,-3.6 -10,-9.8 -3.6,-6.2 ",
  "-3.6,-14.2 0,-8 3.6,-14.1 3.7,-6.2 10,-9.8 6.4,-3.6 14.5,-3.6 8,0 14.3,3.6 6.4,3.6 ",
  "10,9.8 3.6,6.1 3.6,14.1 0,8 -3.6,14.2 -3.6,6.2 -10,9.8 -6.3,3.5 -14.3,3.5 z m 0,-12.4 ",
  "q 3.9,0 7,-1.9 3.1,-2 4.8,-5.4 1.8,-3.5 1.8,-7.8 0,-4.4 -1.8,-7.8 -1.7,-3.5 -4.8,-5.4 ",
  "-3.1,-2 -7,-2 -4,0 -7.1,2 -3.1,2 -4.9,5.4 -1.8,3.4 -1.7,7.8 -0.1,4.3 1.7,7.8 1.8,3.4 ",
  "4.9,5.4 3.1,1.9 7.1,1.9 z m 63.3,12.4 q -8.1,0 -14.5,-3.5 -6.3,-3.6 -10,-9.8 -3.6,-6.2 ",
  "-3.6,-14.2 0,-8 3.6,-14.1 3.7,-6.2 10,-9.8 6.4,-3.6 14.5,-3.6 8,0 14.3,3.6 6.4,3.6 ",
  "10,9.8 3.6,6.1 3.6,14.1 0,8 -3.6,14.2 -3.6,6.2 -10,9.8 -6.3,3.5 -14.3,3.5 z m 0,-12.4 ",
  "q 3.9,0 7,-1.9 3.1,-2 4.8,-5.4 1.8,-3.5 1.8,-7.8 0,-4.4 -1.8,-7.8 -1.7,-3.5 -4.8,-5.4 ",
  "-3.1,-2 -7,-2 -4,0 -7.1,2 -3.1,2 -4.9,5.4 -1.8,3.4 -1.7,7.8 -0.1,4.3 1.7,7.8 1.8,3.4 ",
  "4.9,5.4 3.1,1.9 7.1,1.9 z m 59.4,12.4 q -6.9,0 -12.4,-3.5 -5.5,-3.6 -8.7,-9.7 ",
  "-3.1,-6.2 -3.1,-14.3 0,-7.9 3.1,-14.1 3.2,-6.2 8.6,-9.8 5.5,-3.6 12.5,-3.6 3.7,0 ",
  "7.1,1.2 3.5,1.1 6.2,3.1 2.8,2 4.5,4.5 1.7,2.4 1.9,5.1 l -3.6,0.6 V 26 h 14.2 v 74 h ",
  "-13.4 l -0.6,-12.2 2.8,0.3 q -0.2,2.5 -1.8,4.8 -1.6,2.3 -4.3,4.2 -2.6,1.8 -6,2.9 ",
  "-3.3,1 -7,1 z m 3.2,-11.8 q 4,0 7,-2 3,-2 4.7,-5.5 1.7,-3.5 1.7,-8.2 0,-4.6 -1.7,-8.1 ",
  "-1.7,-3.6 -4.7,-5.5 -3,-2 -7,-2 -4,0 -7,2 -2.9,1.9 -4.6,5.5 -1.6,3.5 -1.6,8.1 0,4.7 ",
  "1.6,8.2 1.7,3.5 4.6,5.5 3,2 7,2 z M 293.5,100 V 26 h 14.2 v 74 z m 52.7,1 q -8.6,0 ",
  "-15,-3.5 -6.4,-3.5 -10,-9.6 -3.6,-6.1 -3.6,-14 0,-6.1 2,-11.2 2,-5.1 5.6,-8.8 3.6,-3.8 ",
  "8.5,-5.8 5,-2.1 10.8,-2.1 5.4,0 10,2 4.6,1.9 7.9,5.5 3.4,3.5 5.2,8.3 1.8,4.8 1.6,10.5 ",
  "l -0.1,4.4 h -42.5 l -2.3,-8.7 h 33.1 l -1.6,1.8 v -2.2 q -0.2,-2.7 -1.8,-4.9 ",
  "-1.5,-2.2 -3.9,-3.4 -2.4,-1.2 -5.4,-1.2 -4.4,0 -7.5,1.7 -3,1.7 -4.6,5 -1.6,3.3 -1.6,8 ",
  "0,4.8 2,8.3 2.1,3.5 5.8,5.5 3.8,1.9 8.9,1.9 3.5,0 6.4,-1.1 2.9,-1.1 6.2,-3.8 l 6.8,9.5 ",
  "q -2.9,2.6 -6.4,4.4 -3.5,1.7 -7.2,2.6 -3.7,0.9 -7.3,0.9 z m 70,21 V 87.3 l 2.9,0.5 q ",
  "-0.2,2.5 -1.9,4.9 -1.6,2.3 -4.3,4.2 -2.6,1.9 -5.8,3 -3.2,1.1 -6.7,1.1 -7,0 -12.5,-3.5 ",
  "-5.4,-3.6 -8.6,-9.8 -3.1,-6.2 -3.1,-14.2 0,-8 3.1,-14.2 3.1,-6.2 8.5,-9.7 5.4,-3.6 ",
  "12.3,-3.6 3.8,0 7.2,1.2 3.5,1.1 6.2,3 2.7,1.9 4.4,4.3 1.7,2.4 1.9,5 l -3.4,0.5 ",
  "0.4,-12.9 h 13.6 V 122 Z m -12.9,-33.3 q 4,0 7,-1.9 3,-1.9 4.6,-5.3 1.7,-3.4 1.7,-8 ",
  "0,-4.6 -1.7,-8 -1.6,-3.5 -4.6,-5.4 -3,-1.9 -7,-1.9 -4,0 -7,2 -3,1.9 -4.7,5.4 -1.6,3.4 ",
  "-1.6,7.9 0,4.5 1.6,8 1.7,3.4 4.7,5.3 3,1.9 7,1.9 z M 462.8,101 q -5.8,0 -10,-2.5 ",
  "-4.1,-2.6 -6.4,-7.3 -2.2,-4.8 -2.2,-11.5 V 47.1 h 14.2 v 30.3 q 0,3.6 1.2,6.3 1.2,2.6 ",
  "3.4,4 2.2,1.4 5.4,1.4 2.3,0 4.3,-0.7 2,-0.8 3.4,-2.2 1.4,-1.4 2.2,-3.3 0.8,-1.9 ",
  "0.8,-4.1 V 47.1 h 14.2 V 100 h -13.5 l -0.5,-10.9 2.6,-1.2 q -1.2,3.7 -4,6.7 -2.8,3 ",
  "-6.7,4.7 -3.9,1.7 -8.4,1.7 z m 46,-1 V 47.1 h 14.2 V 100 Z m 7,-63.8 q -4.1,0 -6.4,-2 ",
  "-2.3,-2 -2.3,-5.7 0,-3.4 2.3,-5.5 2.4,-2.2 6.4,-2.2 4.1,0 6.4,2.1 2.3,2 2.3,5.6 0,3.5 ",
  "-2.4,5.6 -2.3,2.1 -6.3,2.1 z m 20.3,63.8 v -9 l 27.9,-36.2 v 4 h -27.9 V 47.1 h 42.2 v ",
  "9.2 l -26.7,35.3 -0.4,-3.3 h 27.8 V 100 Z"
)

# Centred on the sticker by its 586px advance width, with its baseline at y = 446
wordmark <- function(size = 56, baseline = 446) {
  sprintf('<path transform="translate(%s %s) scale(%s) translate(-293 -100)" fill="%s" d="%s"/>',
          CX, baseline, size / 100, pal$ink, word)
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
