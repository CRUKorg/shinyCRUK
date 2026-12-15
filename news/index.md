# Changelog

## shinyCRUK 0.9.3

### Bug fix

- [`crukRoundingPercentage()`](https://crukorg.github.io/shinyCRUK/reference/crukRoundingPercentage.md)
  now correctly includes a percentage in brackets when the number rounds
  to 1% or 2%.

## shinyCRUK 0.9.2

### Minor tweaks

- [`crukDownloadChartButton()`](https://crukorg.github.io/shinyCRUK/reference/crukDownloadChartButton.md)
  now adds the CRUK stacked logo by default.

## shinyCRUK 0.9.1

### Minor tweaks

- [`crukButton()`](https://crukorg.github.io/shinyCRUK/reference/crukButton.md),
  [`crukDownloadButton()`](https://crukorg.github.io/shinyCRUK/reference/crukDownloadButton.md)
  and
  [`crukDownloadChartButton()`](https://crukorg.github.io/shinyCRUK/reference/crukDownloadChartButton.md)
  gain a `width` argument. It takes a CSS length (e.g. `"300px"`,
  `"100%"`) or a number (treated as pixels). The default, `"250px"`,
  keeps the existing sizing (as wide as the label, between 160px and
  250px); any other value sets an exact width. The width applies to the
  button on the page, not to the PNG produced by
  [`crukDownloadChartButton()`](https://crukorg.github.io/shinyCRUK/reference/crukDownloadChartButton.md).

- [`crukDownloadButton()`](https://crukorg.github.io/shinyCRUK/reference/crukDownloadButton.md)
  and
  [`crukDownloadChartButton()`](https://crukorg.github.io/shinyCRUK/reference/crukDownloadChartButton.md)
  now accept `align = "center"` as well as `"left"` and `"right"`.

- [`crukButton()`](https://crukorg.github.io/shinyCRUK/reference/crukButton.md)
  gains an `align` argument (`"left"`, `"center"` or `"right"`). The
  default, `NULL`, adds no wrapper element, so existing buttons render
  as before.

### Behaviour changes

- `crukButton(width = )` was previously passed through to
  [`shiny::actionButton()`](https://rdrr.io/pkg/shiny/man/actionButton.html).
  It is now handled by
  [`crukButton()`](https://crukorg.github.io/shinyCRUK/reference/crukButton.md)
  itself, so values other than the default are no longer capped at 250px
  by the stylesheet.

- The error message for an invalid `align` in
  [`crukDownloadButton()`](https://crukorg.github.io/shinyCRUK/reference/crukDownloadButton.md)
  and
  [`crukDownloadChartButton()`](https://crukorg.github.io/shinyCRUK/reference/crukDownloadChartButton.md)
  is now “align must be right, left or center”.

## shinyCRUK 0.9.0

### New functions

- [`crukDownloadChartButton()`](https://crukorg.github.io/shinyCRUK/reference/crukDownloadChartButton.md)
  adds a CRUK-styled button that downloads a rendered plotly chart as a
  PNG with a heading, without using plotly’s modebar or any plotly.js
  export. The snapshot is taken in the browser with html2canvas, so it
  needs no server-side Chrome, kaleido or Python and should work on
  shinyapps.io and Posit Connect.
  - The heading and optional subheading can be read from existing page
    elements at click time (`headingId`, `subheadingId`, e.g. an
    [`h3()`](https://rstudio.github.io/htmltools/reference/builder.html)
    and
    [`h4()`](https://rstudio.github.io/htmltools/reference/builder.html))
    or supplied as strings (`heading`, `subheading`). A string takes
    priority over the matching id.
  - Styling and the `type`, `icon` and `align` arguments match
    [`crukDownloadButton()`](https://crukorg.github.io/shinyCRUK/reference/crukDownloadButton.md).
    \# shinyCRUK 0.8.4

### Minor tweaks

- [`crukSources()`](https://crukorg.github.io/shinyCRUK/reference/crukSources.md)
  now accepts dynamic notes or sources, passed via
  [`textOutput()`](https://rdrr.io/pkg/shiny/man/textOutput.html)
  or[`uiOutput()`](https://rdrr.io/pkg/shiny/man/htmlOutput.html) and
  their associated render functions. If passing dynamic sources via
  [`uiOutput()`](https://rdrr.io/pkg/shiny/man/htmlOutput.html), the
  output *must* be a `tagList` of `<li>` items, e.g. created using
  `tags$li()`
- The bullet points are now indented so that they sit underneath the
  headings.

## shinyCRUK 0.8.3

### Minor tweaks

- [`crukKeyStatBox()`](https://crukorg.github.io/shinyCRUK/reference/crukKeyStatBox.md)
  has two new arguments:

  - `showImage` (default `TRUE`) controls whether the image is shown.
  - `boxColour` (default `"#bbc7d9"`) sets the border colour. It only
    accepts hex codes (`#RRGGBB` or `#RGB`) and gives a warning if the
    colour is not one of the CRUK brand colours.

- [`crukKeyStatBox()`](https://crukorg.github.io/shinyCRUK/reference/crukKeyStatBox.md)
  now defaults `image` to the CRUK logo mark, shipped with the package.
  **This is a visible change:** calls that previously gave no image
  (such as `crukKeyStatBox("text")`) now show the logo. Use
  `showImage = FALSE` (or `image = NULL`) to get the old appearance.

- [`crukKeyStatBox()`](https://crukorg.github.io/shinyCRUK/reference/crukKeyStatBox.md)
  now aligns the top of the image with the top of the statement. Images
  are drawn at the top left of their 140px by 140px area instead of
  centered, which affects non-square custom images.

- `crukChartTable():`alt`can now be a`shiny::textOutput()`as well as a character string, so the chart's alt text can be generated reactively. Bind it server-side with`output\$id
  \<-
  renderText({…})`. The rendered text is copied into the chart panel's`aria-label\`,
  with the standard “Please see the table for the data in an accessible
  format.” sentence appended. Until the output first renders, a generic
  fallback label is used.

  - The 15-character minimum for `alt` still applies to character
    strings, but cannot be checked for a `textOutput`, because its text
    only exists at runtime.

- [`crukChartTable()`](https://crukorg.github.io/shinyCRUK/reference/crukChartTable.md):
  Removed the warning for alt text longer than 125 characters.

- [`crukChartTable()`](https://crukorg.github.io/shinyCRUK/reference/crukChartTable.md):
  Static alt text is no longer passed through
  [`glue::glue()`](https://glue.tidyverse.org/reference/glue.html), so
  curly braces in an alt string are now treated as literal text rather
  than evaluated as R code.

- [`crukChartTable()`](https://crukorg.github.io/shinyCRUK/reference/crukChartTable.md):
  Invalid `alt` values (for example a vector, or `NA`) now give a
  clearer error message.

## shinyCRUK 0.8.2

### Bug fixes

- [`crukNavLink()`](https://crukorg.github.io/shinyCRUK/reference/crukNavLink.md)
  now closes any open navbar dropdown menu when `targetDiv` is `NULL`.
  Previously the dropdown was only closed when scrolling to a div.
- [`crukNavLink()`](https://crukorg.github.io/shinyCRUK/reference/crukNavLink.md)
  now scrolls to the top of the new page when `targetDiv` is `NULL`,
  instead of keeping the scroll position from the previous page.

## shinyCRUK 0.8.1

### Minor tweaks

- When near or over 1,000,000
  [`crukRounding()`](https://crukorg.github.io/shinyCRUK/reference/crukRounding.md)
  now uses the word “million”. E.g. `crukRounding(1234567)` gives
  “around 1.2 million”.
- [`crukTable()`](https://crukorg.github.io/shinyCRUK/reference/crukTable.md)
  has a new `fitCells` parameter. Like the existing `fitHeaders`, this
  defaults to `TRUE` and causes table columns to widen to prevent line
  breaks from occurring mid-word.

## shinyCRUK 0.8.0

### New function

- [`crukCheckbox()`](https://crukorg.github.io/shinyCRUK/reference/crukCheckbox.md)
  a CRUK-styled wrapper for
  [`shinyWidgets::prettyCheckbox()`](https://dreamrs.github.io/shinyWidgets/reference/prettyCheckbox.html).
  Check the help page for a note about label length.

### Minor tweaks

- Added 16px margin-bottom to
  [`crukKeyStatBox()`](https://crukorg.github.io/shinyCRUK/reference/crukKeyStatBox.md).
  The function now has the same margin-bottom as general paragraph
  styling.

## shinyCRUK 0.7.1

### Minor tweaks

- [`crukDownloadButton()`](https://crukorg.github.io/shinyCRUK/reference/crukDownloadButton.md)
  now has an `align` property, which sets its location within its parent
  container to be either right-aligned (default) or left-aligned.

### Bug fixes

- Fixed dodgy formatting of the bug fixes section below, lol.

## shinyCRUK 0.7.0

### New functions

- New
  [`crukNavLink()`](https://crukorg.github.io/shinyCRUK/reference/crukNavLink.md)
  and
  [`crukNavLinkSetup()`](https://crukorg.github.io/shinyCRUK/reference/crukNavLinkSetup.md)
  functions - Wraps scrollToDivWhenReady.js and onclick, facilitating
  navigation using
  [`crukValueBox()`](https://crukorg.github.io/shinyCRUK/reference/crukValueBox.md),
  or any other navigation element. Can be used to set up multiple
  onclick events at once, tidying code.

### Bug fixes

- [`crukRounding()`](https://crukorg.github.io/shinyCRUK/reference/crukRounding.md)
  now uses the correct “around” / “nearly” / “more than” thresholds for
  numbers of 1 million and above. The thresholds had been copied from
  the 100,000+ range without being scaled, so most numbers in the
  millions were described too early as “nearly” or “around”
  (e.g. 1,090,747 returned “nearly 1,090,000” instead of “around
  1,090,000”). The 100 million+ range also rounded rather than floored
  in its “more than” wording. Output wording will change for many values
  of 1 million and above, for example 1,234,567 now returns “more than
  1,230,000” rather than “around 1,230,000”.
- Corrected the
  [`crukRounding()`](https://crukorg.github.io/shinyCRUK/reference/crukRounding.md)
  example for `156789`, which should return “nearly 157,000”

### Minor tweaks

- Slightly bumped header font size in crukTable(), from 0.6875rem (11px
  with
  [`crukTheme()`](https://crukorg.github.io/shinyCRUK/reference/crukTheme.md))
  to 0.75rem (12px with
  [`crukTheme()`](https://crukorg.github.io/shinyCRUK/reference/crukTheme.md))

## shinyCRUK 0.6.2

- Minor update to
  [`crukTable()`](https://crukorg.github.io/shinyCRUK/reference/crukTable.md)
  function:
  - Removed default all-caps header styling. Now headers are in whatever
    case your column headings are. Rename column headings before passing
    them to
    [`crukTable()`](https://crukorg.github.io/shinyCRUK/reference/crukTable.md)
    or restyle them as you would in `reactable`.
  - Added `fitHeaders` argument, set to `TRUE` by default. This enables
    minor automatic resizing of column header widths. Pass the reactive
    from
    [`window_is_narrow()`](https://crukorg.github.io/shinyCRUK/reference/window_is_narrow.md)
    to the `mobile` argument to slightly reduce font sizes, column
    widths, and padding when table is below the breakpoint set in
    [`window_is_narrow()`](https://crukorg.github.io/shinyCRUK/reference/window_is_narrow.md)
    (default is 900px). Header columns will widths will attempt to
    shrink to just a bit wider than the longest word in the heading
    cell. Set `fitHeaders` to `FALSE` to disable this and enable
    `reactable`’s default behaviour (which allows line breaks mid-word).
    Manually editing column widths with `colDef()` is respected.

## shinyCRUK 0.6.1

### New functions

- New
  [`window_is_narrow()`](https://crukorg.github.io/shinyCRUK/reference/window_is_narrow.md)
  helper function. Calling this function on a reactive returned from
  [`window_size_server()`](https://crukorg.github.io/shinyCRUK/reference/window_size.md)
  returns TRUE if screen width is smaller than a chosen breakpoint
  (default is 900 pixels).

### Bug fixes

- Fixed an issue where
  [`crukRadioButton()`](https://crukorg.github.io/shinyCRUK/reference/crukRadioButton.md)
  wouldn’t grow above 48px, causing text to overflow the box if it
  wrapped onto a second line.
- [`crukTable()`](https://crukorg.github.io/shinyCRUK/reference/crukTable.md):
  The line above the pagination bar is now 3px solid black, as is the
  right-hand divider on the row header column
  (`colDef(rowHeader = TRUE)`).
- [`crukTable()`](https://crukorg.github.io/shinyCRUK/reference/crukTable.md):
  Tupplying `defaultPageSize` now switches pagination on (it was
  silently ignored while `pagination` was `FALSE`). Setting both
  `pagination = FALSE` and `defaultPageSize` warns that the page size is
  ignored.
- [`crukTable()`](https://crukorg.github.io/shinyCRUK/reference/crukTable.md):
  Treviously, passing the width returned from
  [`window_size_server()`](https://crukorg.github.io/shinyCRUK/reference/window_size.md)
  would redraw the every time the screen changed size. This caused a bug
  where paginated tables would be redrawn every time the user navigates
  to a page with fewer than `defaultPageSize` entries, which would reset
  the pagination to the first page. Now a new `mobile` parameter is
  designed to work with the new
  [`window_is_narrow()`](https://crukorg.github.io/shinyCRUK/reference/window_is_narrow.md)
  function, which only updates when the screen width cross the
  breakpoint, preventing redrawing.

## shinyCRUK 0.6.0

### New functions

- [`crukKeyStatBox()`](https://crukorg.github.io/shinyCRUK/reference/crukKeyStatBox.md)
  adds a bordered box containing a key statement and, optionally, an
  image.
  - `statement` accepts a single character string, or a Shiny output
    such as
    [`textOutput()`](https://rdrr.io/pkg/shiny/man/textOutput.html) or
    [`uiOutput()`](https://rdrr.io/pkg/shiny/man/htmlOutput.html), so
    the statement can be reactive.
  - `image` is optional. It takes the file name of an image in the app’s
    `www` folder and displays it at 140px by 140px. It is treated as
    decorative (`alt = ""`).
  - The layout responds to the width of the box rather than the width of
    the page (a CSS container query). The image sits to the left of the
    statement when there is room, and above it otherwise.

### Changes to `crukChartTable()`

#### Breaking changes

- `dataSourceText` is now the displayed text, and `dataSourceLink` is
  the URL the user goes to when they click on it. The URL is no longer
  displayed. Previously, unless the link was a `shinyapps.io` URL ending
  in `#`, the URL was printed after the source text.

#### New features

- `dataSourceText` and `dataSourceLink` are now optional. If neither is
  supplied, no source line is added and the words “Data source” do not
  appear. If only `dataSourceText` is supplied, it is shown as plain
  text without a link. If `dataSourceLink` is supplied without
  `dataSourceText`, it is ignored with a warning.
- `dataSourceLink` now accepts
  [`shiny::textOutput()`](https://rdrr.io/pkg/shiny/man/textOutput.html)
  and
  [`shiny::uiOutput()`](https://rdrr.io/pkg/shiny/man/htmlOutput.html)
  as well as a character string, so the link can be reactive. The
  rendered value is used as the destination of the link and is not
  displayed. Only `http(s)://` URLs are used.
- A top-level `div` supplied as `dataSourceText` (the default for
  [`textOutput()`](https://rdrr.io/pkg/shiny/man/textOutput.html) and
  [`uiOutput()`](https://rdrr.io/pkg/shiny/man/htmlOutput.html)) is now
  converted to a `span`, so it stays on the same line as the “Data
  source:” label.

#### Bug fixes

- The data source line is now sized to its full text in
  `crukChartTable.css`, so “Data source: …” no longer wraps onto two
  lines.
- Alt text over 125 characters now gives a warning instead of an error.
  Alt text under 15 characters, or empty, still errors.
- Documentation: fixed the “Title” tab typo (now “Table”) and a stray
  `#'` in the examples.

## shinyCRUK 0.5.1

- [`crukTable()`](https://crukorg.github.io/shinyCRUK/reference/crukTable.md)
  gains `WindowSize`, `mobileBreakpoint` and `mobileMaxWidth` arguments.
  Pass the reactive from
  [`window_size_server()`](https://crukorg.github.io/shinyCRUK/reference/window_size.md)
  to draw a compact table (smaller fonts, padding and column widths) on
  narrow screens.
- [`crukChartTable()`](https://crukorg.github.io/shinyCRUK/reference/crukChartTable.md)
  now fills its container’s width, and content that is too wide scrolls
  horizontally inside the card instead of widening the page.
- [`centralColumn()`](https://crukorg.github.io/shinyCRUK/reference/centralColumn.md):
  on screens under 992px, one wide child (e.g. a table) no longer
  stretches the whole column, and the page, past the screen edge.
- [`crukTitle()`](https://crukorg.github.io/shinyCRUK/reference/crukTitle.md)’
  subtitle now resizes properly on mobile.

## shinyCRUK 0.5.0

- New
  [`crukTooltip()`](https://crukorg.github.io/shinyCRUK/reference/crukTooltip.md)
  function, a tooltip based on the Helix design system’s Popover

## shinyCRUK 0.4.0

### New features

- New
  [`crukTable()`](https://crukorg.github.io/shinyCRUK/reference/crukTable.md)
  family of functions, built as a wrapper around
  [`reactable::reactable()`](https://glin.github.io/reactable/reference/reactable.html).
  - [`crukTable()`](https://crukorg.github.io/shinyCRUK/reference/crukTable.md)
    creates a styled table that can be used outside of shiny (eg. in
    RMarkdown or Quarto docs)
    - [`renderCrukTable()`](https://crukorg.github.io/shinyCRUK/reference/renderCrukTable.md)
      renders a
      [`crukTable()`](https://crukorg.github.io/shinyCRUK/reference/crukTable.md)
      in a reactive environment so allowing the user to pass reactive
      variables
    - [`crukTableOutput()`](https://crukorg.github.io/shinyCRUK/reference/crukTableOutput.md)
      is a matching output function for
      [`renderCrukTable()`](https://crukorg.github.io/shinyCRUK/reference/renderCrukTable.md)
- New
  [`crukDownloadButton()`](https://crukorg.github.io/shinyCRUK/reference/crukDownloadButton.md),
  a CRUK-styled wrapper around
  [`shiny::downloadButton()`](https://rdrr.io/pkg/shiny/man/downloadButton.html).
  Like
  [`crukButton()`](https://crukorg.github.io/shinyCRUK/reference/crukButton.md),
  it takes `type` (`"primary"` or `"secondary"`) and an optional
  Material Symbols `icon`.

### Bug fixes

- [`crukChartTable()`](https://crukorg.github.io/shinyCRUK/reference/crukChartTable.md):
  `dataSourceText` now accepts
  [`shiny::textOutput()`](https://rdrr.io/pkg/shiny/man/textOutput.html)
  or
  [`shiny::uiOutput()`](https://rdrr.io/pkg/shiny/man/htmlOutput.html),
  so the data source label can update reactively. Previously, tag
  objects were converted to a string and showed as raw markup.

## shinyCRUK 0.3.0

- First time creating updating the news!
