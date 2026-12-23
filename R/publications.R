# R/publications.R
#
# Helpers the pages call to list publications. They read
# data/publications.json, which R/refresh-publications.R writes from Zotero,
# and print HTML. Nothing about a publication is typed here: each entry is
# Zotero's APA citation, with the title linked to the DOI or address, buttons
# for the PDF, DOI or link, and replication data, and any Award, "Commentary",
# and "Cited in" lines from the item's Extra field (plan Sections 5 and 6).
# An entry whose only button would be "Link" has none: its title is the link.
#
# In a page (pages run from the project folder; execute-dir in _quarto.yml):
#
#   ```{r}
#   #| echo: false
#   #| output: asis
#   source("R/publications.R")
#   pub_list(c("articles", "commentaries", "chapters", "working-papers"))
#   ```
#
# Functions
#   pub_list(sections, root = "../", heading = "h2", jump = FALSE)
#                                                      entries under year headings
#   pub_latest(n = 3, root = "")                       the n newest, for Home
#   pub_keys(keys, root = "../")                       chosen items, for About
#   pub_count(sections)                                how many items
#   book_header(key, publisher, root = "../")          a book's title, line, buttons
#   book_cited(key)                                    a book's "Cited in" lines
#   book_card(key, cover, height, root = "")           a book's cover and line, for Home
# `root` is the path from the page to the site's top folder ("../" for a page
# one folder down, such as /publications/; "" for Home), so the PDF links work
# whatever address the site is served from.

suppressPackageStartupMessages(library(jsonlite))

pub_data <- fromJSON("data/publications.json", simplifyVector = FALSE)$items

esc <- function(x) htmltools::htmlEscape(x)

# Prints HTML as a raw block, so Pandoc passes it through untouched (it would
# otherwise read Markdown inside it, turning the underscores in some
# addresses into italics).
emit <- function(html) cat("\n```{=html}\n", paste(html, collapse = "\n"), "\n```\n\n", sep = "")

# Zotero writes characters such as en dashes and curly quotes as numeric
# entities (&#x2013;); turn those into the characters, keeping &amp;.
decode_numeric <- function(s) {
  m <- gregexpr("&#x([0-9A-Fa-f]+);", s)
  regmatches(s, m) <- lapply(regmatches(s, m), function(e) {
    vapply(e, function(x) intToUtf8(strtoi(sub("&#x(.*);", "\\1", x), 16L)), "")
  })
  s
}

# A pattern that finds the title in the citation even where Zotero and the
# title differ in quote marks or dashes, or the citation writes & as &amp;.
title_pattern <- function(title) {
  chars <- strsplit(title, "")[[1]]
  paste(vapply(chars, function(ch) {
    if (ch %in% c("'", "\u2019", "\u2018")) return("['\u2019\u2018]")
    if (ch %in% c('"', "\u201c", "\u201d")) return("[\"\u201c\u201d]")
    if (ch %in% c("-", "\u2013", "\u2014")) return("[-\u2013\u2014]")
    if (ch == "&") return("&amp;")
    if (grepl("[][(){}.*+?^$|\\\\]", ch)) return(paste0("\\", ch))
    ch
  }, ""), collapse = "")
}

pub_link <- function(x) {
  if (!is.null(x$doi)) paste0("https://doi.org/", x$doi) else x$url
}

# Zotero's citation, without its trailing address, with the title linked.
pub_citation <- function(x) {
  cit <- decode_numeric(trimws(x$citation))
  cit <- sub("\\s*https?://\\S+\\s*$", "", cit)
  href <- pub_link(x)
  if (!is.null(href)) {
    m <- regexpr(title_pattern(x$title), cit, perl = TRUE)
    if (m > 0) {
      found <- regmatches(cit, m)
      regmatches(cit, m) <- paste0('<a href="', esc(href), '">', found, "</a>")
    }
  }
  cit
}

btn <- function(href, icon, label) {
  paste0('<a class="pub-btn" href="', esc(href), '"><i class="bi bi-', icon,
         '" aria-hidden="true"></i> ', label, "</a>")
}

# `title_linked` says whether the citation's title already links to the item's
# address. A "Link" button standing alone would then only repeat the title's
# link, as it did on every Media entry, so it is left out (Thomas,
# 23 December 2026). It stays beside a PDF or replication-data button, and
# wherever the title could not be linked.
pub_buttons <- function(x, root, title_linked = FALSE) {
  b <- character()
  if (!is.null(x$pdf)) b <- c(b, btn(paste0(root, x$pdf), "file-earmark-pdf", "PDF"))
  alone <- is.null(x$pdf) && is.null(x$data)
  if (!is.null(x$doi)) {
    b <- c(b, btn(paste0("https://doi.org/", x$doi), "link-45deg", "DOI"))
  } else if (!is.null(x$url) && !(alone && title_linked)) {
    b <- c(b, btn(x$url, "box-arrow-up-right", "Link"))
  }
  if (!is.null(x$data)) b <- c(b, btn(x$data, "database", "Replication data"))
  if (length(b)) paste0('<div class="pub-buttons">', paste(b, collapse = ""), "</div>") else ""
}

# "International Monetary Fund (2025). Title (DP 2025/005)": the body and year
# stay plain, the rest links to the document.
cited_item <- function(ci) {
  m <- regmatches(ci$text, regexec("^(.*?\\(\\d{4}\\)\\.\\s)(.*)$", ci$text))[[1]]
  head <- if (length(m) == 3) m[2] else ""
  rest <- if (length(m) == 3) m[3] else ci$text
  rest_html <- if (!is.null(ci$url)) paste0('<a href="', esc(ci$url), '">', esc(rest), "</a>") else esc(rest)
  paste0("<li>", esc(head), rest_html, "</li>")
}

cited_year <- function(ci) {
  y <- regmatches(ci$text, regexpr("\\((\\d{4})\\)", ci$text))
  if (length(y)) as.integer(gsub("\\D", "", y)) else 0L
}

# "Commentary" (published commentaries on the work) and "Cited in" each fold
# away whole under their label, however few lines they hold, as on Books
# (Thomas, 21 December 2026).
pub_fold <- function(label, lines, class = "pub-fold") {
  paste0('<details class="', class, '"><summary>', label, "</summary><ul>",
         paste(lines, collapse = ""), "</ul></details>")
}

# The documents citing a work, newest first. With `count`, the label gives
# their number, "Cited in (29)", so a closed fold still shows how widely the
# work is cited (Thomas, 23 December 2026); Books keeps the plain label, to
# match its "Praise" and "Reviewed in" folds.
cited_fold <- function(ci, class = "pub-fold", count = TRUE) {
  ci <- ci[order(-vapply(ci, cited_year, 0L))]
  label <- if (count) paste0('Cited in <span class="pub-fold-count">(', length(ci), ")</span>") else "Cited in"
  pub_fold(label, vapply(ci, cited_item, ""), class)
}

pub_notes <- function(x) {
  out <- character()
  for (a in unlist(x$awards)) {
    out <- c(out, paste0('<p class="pub-note"><span class="pub-note-label"><i class="bi bi-award" aria-hidden="true"></i> Award</span> ',
                         esc(a), "</p>"))
  }
  co <- x$commentary
  if (length(co)) {
    co <- co[order(vapply(co, cited_year, 0L))]    # oldest first
    out <- c(out, pub_fold("Commentary", vapply(co, cited_item, "")))
  }
  if (length(x$cited_in)) out <- c(out, cited_fold(x$cited_in))
  paste(out, collapse = "")
}

pub_entry <- function(x, root = "../", notes = TRUE) {
  cit <- pub_citation(x)
  title_linked <- grepl("<a href=", cit, fixed = TRUE)
  paste0('<article class="pub-entry"><p class="pub-cite">', cit, "</p>",
         pub_buttons(x, root, title_linked), if (notes) pub_notes(x), "</article>")
}

pub_items <- function(sections) Filter(function(x) x$section %in% sections, pub_data)

pub_count <- function(sections) length(pub_items(sections))

# `heading` is the level of the year headings: "h2" where the years are the
# page's sections (Academic Writing), "h3" where they sit under a section
# heading (Policy & Advisory, under "Policy reports"). With `jump`, a row of
# links to the years comes first, for a long page (Academic Writing; Thomas,
# 23 December 2026); each links to its year heading's id.
pub_list <- function(sections, root = "../", heading = "h2", jump = FALSE) {
  items <- pub_items(sections)       # already newest first
  years <- unique(vapply(items, function(x) x$year, ""))
  if (jump) {
    emit(paste0('<nav class="pub-jump" aria-label="Jump to a year"><span class="pub-jump-label">Jump to</span>',
                paste0('<a href="#y', years, '">', years, "</a>", collapse = ""), "</nav>"))
  }
  emit(vapply(years, function(y) {
    in_year <- Filter(function(x) identical(x$year, y), items)
    paste0('<section class="pub-year" aria-labelledby="y', y, '"><', heading, ' class="pub-year-heading" id="y', y, '">', y,
           "</", heading, ">",
           '<div class="pub-year-entries">', paste(vapply(in_year, pub_entry, "", root = root), collapse = ""),
           "</div></section>")
  }, ""))
  invisible()
}

pub_latest <- function(n = 3, root = "") {
  items <- Filter(function(x) x$section != "media", pub_data)
  emit(vapply(head(items, n), pub_entry, "", root = root, notes = FALSE))
  invisible()
}

# Books page (books/index.qmd). The page writes the cover, blurb, praise, and
# reviews, which come from kentikelenis.net (decision 18); these helpers add
# what Zotero holds: the title, the co-authors, year, and publisher, and the
# PDF, DOI, and replication-data buttons (book_header), then any "Cited in"
# lines, folded (book_cited).

pub_item <- function(key) {
  x <- Filter(function(x) identical(x$key, key), pub_data)
  if (!length(x)) stop("Not in data/publications.json: ", key)
  x[[1]]
}

# "Alexandros Kentikelenis", or "A, B, and C": everyone but Thomas.
coauthors <- function(x) {
  others <- Filter(function(cr) !identical(cr$family, "Stubbs"), x$creators)
  names <- vapply(others, function(cr) paste(cr$given, cr$family), "")
  if (length(names) <= 2) paste(names, collapse = " and ")
  else paste0(paste(head(names, -1), collapse = ", "), ", and ", tail(names, 1))
}

# The address for the book's heading, from its main title:
# "A Thousand Cuts: ..." gives "a-thousand-cuts".
book_id <- function(x) {
  main <- sub(":.*$", "", x$title)
  gsub("(^-|-$)", "", gsub("[^a-z0-9]+", "-", tolower(main)))
}

# `publisher` is the publisher's page for the book, linked from its name.
book_header <- function(key, publisher = NULL, root = "../") {
  x <- pub_item(key)
  venue <- if (!is.null(publisher)) paste0('<a href="', esc(publisher), '">', esc(x$venue), "</a>") else esc(x$venue)
  meta <- c(paste("With", esc(coauthors(x))), esc(x$year), venue)
  b <- character()
  # A book has a PDF only when it is open access (pdf_open_books in the
  # refresh script).
  if (!is.null(x$pdf)) b <- c(b, btn(paste0(root, x$pdf), "file-earmark-pdf", "Open access PDF"))
  if (!is.null(x$doi)) b <- c(b, btn(paste0("https://doi.org/", x$doi), "link-45deg", "DOI"))
  if (!is.null(x$data)) b <- c(b, btn(x$data, "database", "Replication data"))
  emit(paste0('<h2 class="book-title" id="', book_id(x), '">', esc(x$title), "</h2>",
              '<p class="book-meta">', paste(meta, collapse = " · "), "</p>",
              if (length(b)) paste0('<div class="pub-buttons">', paste(b, collapse = ""), "</div>")))
  invisible()
}

# On Books, "Cited in" takes the style of the "Praise" and "Reviewed in" folds
# (.book-fold; Thomas, 11 November 2026).
book_cited <- function(key) {
  ci <- pub_item(key)$cited_in
  if (length(ci)) emit(cited_fold(ci, class = "book-fold", count = FALSE))
  invisible()
}

# Home: a book's cover beside its title and one line (co-author, publisher,
# year, and "Open access" when the book has its PDF on the site), the whole
# card linking to the book on the Books page, as in the approved mock-up. The
# cover is decorative here (empty alt text): the title follows it inside the
# same link.
# `height` is the cover's height at 110px wide, so the page does not shift as
# the image loads.
book_card <- function(key, cover, height, root = "") {
  x <- pub_item(key)
  meta <- c(paste("With", esc(coauthors(x))), paste0(esc(x$venue), ", ", esc(x$year)),
            if (!is.null(x$pdf)) "Open access")
  paste0('<a class="home-book" href="', root, "books/index.html#", book_id(x), '">',
         '<img src="', root, esc(cover), '" alt="" width="110" height="', height, '">',
         '<span><span class="home-book-title">', esc(x$title), "</span>",
         '<span class="home-book-meta">', paste(meta, collapse = " · "), "</span></span></a>")
}

pub_keys <- function(keys, root = "../") {
  by_key <- setNames(pub_data, vapply(pub_data, function(x) x$key, ""))
  missing <- setdiff(keys, names(by_key))
  if (length(missing)) stop("Not in data/publications.json: ", paste(missing, collapse = ", "))
  emit(vapply(by_key[keys], pub_entry, "", root = root, notes = FALSE))
  invisible()
}
