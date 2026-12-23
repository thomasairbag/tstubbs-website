# R/make-share-card.R
#
# Draws the picture that Bluesky, LinkedIn, X, WhatsApp, and the like show
# beside a link to the site: images/share-card.jpg, 1200 x 630 px, the size
# those services expect. It shows the name, the post, the institution, and the
# site's address on the page colour, in the site's own typefaces, beside the
# portrait. _quarto.yml names the file (website: image), and Quarto writes it
# into every page's Open Graph and Twitter card tags.
#
# The name, post, institution, and address come from data/site.yml, so run
# this again after changing any of them, or the portrait, then render.
#
# How: the card is a small web page, with the fonts and the portrait written
# into it, which Microsoft Edge (or Chrome) photographs without opening a
# window; magick then trims the picture to size and saves it as a JPEG. Needs
# the jsonlite, yaml, htmltools, and magick packages, and Edge or Chrome. If
# the browser is somewhere unusual, set TSTUBBS_BROWSER to its full path.
#
# Run from the project folder: Rscript R/make-share-card.R

suppressPackageStartupMessages({
  library(jsonlite)
  library(magick)
})

out_file <- "images/share-card.jpg"
card_w <- 1200
card_h <- 630

site <- yaml::read_yaml("data/site.yml")
esc <- function(x) htmltools::htmlEscape(x)
address <- sub("/$", "", sub("^https?://", "", site$url))

# A file as a data: address, so the page needs nothing beside itself.
# base64_enc() breaks its output into lines, which a CSS url("...") cannot
# hold, so the line breaks are taken out.
data_uri <- function(path, type) {
  b64 <- base64_enc(readBin(path, "raw", file.size(path)))
  paste0("data:", type, ";base64,", gsub("\\s", "", b64))
}

# Colours and typefaces as in styles/custom.scss (decision 19).
html <- paste0('<!doctype html>
<html lang="en-GB">
<head>
<meta charset="utf-8">
<style>
@font-face { font-family: "Fraunces"; font-style: normal; font-weight: 400 600;
  src: url("', data_uri("fonts/fraunces/Fraunces-roman-latin.woff2", "font/woff2"), '") format("woff2"); }
@font-face { font-family: "Fraunces"; font-style: italic; font-weight: 400;
  src: url("', data_uri("fonts/fraunces/Fraunces-italic-latin.woff2", "font/woff2"), '") format("woff2"); }
@font-face { font-family: "IBM Plex Sans"; font-style: normal; font-weight: 400 600;
  src: url("', data_uri("fonts/ibm-plex-sans/IBMPlexSans-roman-latin.woff2", "font/woff2"), '") format("woff2"); }
html, body { margin: 0; background: #FAF8F3; }
.card { position: absolute; left: 0; top: 0; width: ', card_w, 'px; height: ', card_h, 'px;
  display: grid; grid-template-columns: minmax(0, 1fr) 420px; background: #FAF8F3; overflow: hidden; }
.text { display: flex; flex-direction: column; justify-content: center; padding: 0 56px 0 72px; }
h1 { margin: 0 0 26px; font: 600 86px/1.05 "Fraunces", Georgia, serif; letter-spacing: -0.01em; color: #1C1B19; }
.post { margin: 0; font: italic 400 34px/1.35 "Fraunces", Georgia, serif; color: #5F5A52; }
.address { margin: 44px 0 0; padding-top: 26px; border-top: 2px solid #DDD6CB;
  font: 500 28px/1 "IBM Plex Sans", Arial, sans-serif; color: #7B2D26; }
img { display: block; width: 420px; height: ', card_h, 'px; object-fit: cover; object-position: 45% 30%; }
</style>
</head>
<body>
<div class="card">
  <div class="text">
    <h1>', esc(site$name), '</h1>
    <p class="post">', esc(site$title), '</p>
    <p class="post">', esc(site$institution$name), '</p>
    <p class="address">', esc(address), '</p>
  </div>
  <img src="', data_uri("images/portrait-720.webp", "image/webp"), '" alt="">
</div>
</body>
</html>')

browser <- Sys.getenv("TSTUBBS_BROWSER", "")
if (!nzchar(browser)) {
  candidates <- c(
    "C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe",
    "C:/Program Files/Microsoft/Edge/Application/msedge.exe",
    "C:/Program Files/Google/Chrome/Application/chrome.exe",
    "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome",
    "/Applications/Microsoft Edge.app/Contents/MacOS/Microsoft Edge"
  )
  found <- candidates[file.exists(candidates)]
  if (!length(found)) stop("Edge or Chrome not found: set TSTUBBS_BROWSER to the browser's full path.")
  browser <- found[1]
}

work <- tempfile("share-card-")
dir.create(work)
on.exit(unlink(work, recursive = TRUE), add = TRUE)
page <- file.path(work, "card.html")
shot <- file.path(work, "card.png")
writeLines(html, page, useBytes = TRUE)

# The window is taller than the card, and magick trims the picture below, so
# the result does not depend on how much of the window the browser gives the
# page. A profile folder of its own keeps this apart from any open browser.
status <- system2(browser, c(
  "--headless=new", "--disable-gpu", "--hide-scrollbars", "--no-first-run",
  "--force-device-scale-factor=1", "--virtual-time-budget=5000",
  paste0("--window-size=", card_w, ",", card_h + 200),
  shQuote(paste0("--user-data-dir=", normalizePath(work, winslash = "/"), "/profile")),
  shQuote(paste0("--screenshot=", normalizePath(shot, winslash = "/", mustWork = FALSE))),
  shQuote(paste0("file:///", normalizePath(page, winslash = "/")))
), stdout = FALSE, stderr = FALSE)
if (!file.exists(shot)) stop("The browser took no picture (exit status ", status, ").")

card <- image_crop(image_read(shot), paste0(card_w, "x", card_h, "+0+0"))
info <- image_info(card)
if (info$width != card_w || info$height != card_h) {
  stop("The picture is ", info$width, " x ", info$height, ", not ", card_w, " x ", card_h, ".")
}
image_write(card, out_file, format = "jpeg", quality = 90)
cat("Wrote ", out_file, " (", card_w, " x ", card_h, ", ", round(file.size(out_file) / 1024), " KB)\n", sep = "")
