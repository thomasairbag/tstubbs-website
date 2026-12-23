# Changelog

One entry per change to the site's pages, design, or set-up, newest first. New publications and CV updates are not listed; the commit history records them.

## 23 December 2026: navigation and design tweaks

Twelve changes from a review of the site's design and navigation.

- Academic Writing: a "Jump to" row of years above the list, and, from 768px wide, each year stays in view beside its entries as they scroll past.
- Academic Writing and Policy & Advisory: the "Cited in" label gives the number of citing documents, as in "Cited in (29)", so a closed fold shows how widely a work is cited. Books keeps the plain label, beside "Praise" and "Reviewed in".
- Media: the "Link" button is gone from every entry, since the title is already the link, which makes the page about a fifth shorter. The "Press enquiries" text keeps to the width of prose on the other pages; it ran the full column.
- Menu bar: each profile icon shows its name on hover and on keyboard focus.
- Home: the two book titles are oxblood and underlined, like links elsewhere; they were black until hovered.
- Links in page text are underlined at 60% strength, and in full on hover and keyboard focus.
- Phones: the PDF, DOI, and other buttons, the "Commentary" and "Cited in" labels, and the "Jump to" years are about 32px high, easier to tap; the buttons were 24px and the labels 20px.
- CV: the PDF opens in its frame without Chrome's and Edge's strip of page thumbnails.
- Link previews: every page carries Open Graph and Twitter card tags, so a link shared on Bluesky, LinkedIn, X, WhatsApp, and the like shows a card with the page's title, its description, and a picture (`images/share-card.jpg`, drawn by `R/make-share-card.R`).
- About: from 1,200px wide, an "On this page" list to the right of the text links to the sections and the three research strands, stays in view, and marks the one being read. The strand headings are larger, and the first strand's text is in two paragraphs.

## 22 December 2026: a date on About

- About: Director of Undergraduate Education from 2022 to 2025, as in the CV of 19 November 2026 (the page said 2026).

## 21 December 2026: "Cited in" folds, and "Commentary"

- Academic Writing and Policy & Advisory: "Cited in" now folds away whole under its label, as on Books, however many lines it holds; before, three lines showed and the rest folded.
- Academic Writing: a "Commentary" fold, above "Cited in", names a published commentary on the work, from a new `site-commented:` line in the item's Extra field in Zotero. Two articles have one: *Social protection and the International Monetary Fund* (James Pfeiffer, 2025) and *The impact of IMF conditionality on government health expenditure* (Sanjeev Gupta, 2017).

## 17 November 2026: the rebuilt site goes live

The first release of tstubbs.net as a static Quarto site on GitHub Pages, replacing the Owlstown site at www.tstubbs.net. Its source, with full history, is in the public repository thomasairbag/tstubbs-website.

- Pages: Home, About, Books, Academic Writing, Policy & Advisory, Media, Teaching, CV, and Contact. The menu (About, Books, Academic Writing, Policy & Advisory, Media, Teaching, CV) shows in full from 992px wide, with email and four profile links beside it.
- Publications come from Thomas's Zotero library, so each is edited in one place, with Zotero's APA citations: 45 articles, commentaries, chapters, and working papers on Academic Writing, 14 policy reports on Policy & Advisory, and 20 pieces of public writing on Media, each by year, and the two books on Books. 60 of them have their PDF on the site, and every item has a DOI or a link.
- Where they apply, entries carry a Data button for replication data (16 works), an award line (3), and "Cited in" lines naming the policy documents that cite them (123 lines on 28 works), with long lists folded.
- Books: both books with their covers and descriptions, and *Greening the International Monetary Fund* with its open-access PDF; *A Thousand Cuts* also with praise, the journals that reviewed it, and the documents citing it.
- Home: the portrait, posts, introduction, and a box on IMF Monitor; areas of expertise; the two books; the three newest publications. About: biography, research in three strands with selected work, policy engagement, and service. Teaching: modules, doctoral supervision, and a note for prospective PhD students.
- The CV is one PDF at a fixed address, shown on the CV page (download only on phones), and kept current from Thomas's own copy.
- The domain: tstubbs.net works without `www` for the first time, `www.tstubbs.net` redirects to it, and every page is served over HTTPS.
- Old addresses: Academic Writing and CV keep their Owlstown addresses (`/publications/` and `/cv/`). Every other old address, such as a single publication's page, shows the "page not found" page, which links to Home, Academic Writing, and Contact; the site has no redirects.
- Design: Fraunces for headings and IBM Plex Sans for text, both self-hosted, with an oxblood accent.
- Accessibility (WCAG 2.2 AA): a skip link, visible keyboard focus, alt text, layouts for phones, and checks with axe. Phones don't turn dates and numbers into phone-number links.
- Each page has its own search description, and every page carries Google Analytics, reporting to the existing Analytics property. The sitemap is submitted to Google Search Console.
