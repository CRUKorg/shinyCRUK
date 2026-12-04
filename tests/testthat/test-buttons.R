# Helpers ----------------------------------------------------------------------

# Number of (fixed-string) matches of `pattern` in a single string
count_matches <- function(x, pattern) {
  m <- gregexpr(pattern, x, fixed = TRUE)[[1]]
  sum(m > 0)
}

wrapper_center <- '<div style="display: flex; flex-direction: column; align-items: center;">'


# Internal helpers -------------------------------------------------------------

test_that("cruk_button_width_style() returns NULL when no override is needed", {
  expect_null(cruk_button_width_style(NULL))
  expect_null(cruk_button_width_style("250px"))
  expect_null(cruk_button_width_style(250))
})

test_that("cruk_button_width_style() fixes width, min-width and max-width", {
  px <- cruk_button_width_style("400px")
  expect_match(px, "width: 400px", fixed = TRUE)
  expect_match(px, "min-width: 400px", fixed = TRUE)
  expect_match(px, "max-width: 400px", fixed = TRUE)

  expect_match(cruk_button_width_style(400), "max-width: 400px", fixed = TRUE)
  expect_match(cruk_button_width_style("100%"), "max-width: 100%", fixed = TRUE)
})

test_that("cruk_button_width_style() starts with a semicolon so it can follow a user style", {
  expect_match(cruk_button_width_style("400px"), "^;")
})

test_that("cruk_button_width_style() rejects invalid CSS lengths", {
  expect_error(cruk_button_width_style("wide"))
  expect_error(cruk_button_width_style(c("100px", "200px")))
})

test_that("cruk_align_wrapper() maps align to flex alignment", {
  btn <- htmltools::tags$button("x")

  expect_s3_class(cruk_align_wrapper(btn, "right"), "shiny.tag")
  expect_match(
    as.character(cruk_align_wrapper(btn, "right")),
    "align-items: flex-end;",
    fixed = TRUE
  )
  expect_match(
    as.character(cruk_align_wrapper(btn, "left")),
    "align-items: flex-start;",
    fixed = TRUE
  )
  expect_match(
    as.character(cruk_align_wrapper(btn, "center")),
    "align-items: center;",
    fixed = TRUE
  )
  expect_match(
    as.character(cruk_align_wrapper(btn, "center")),
    "<button>x</button>",
    fixed = TRUE
  )
})


# crukButton() -----------------------------------------------------------------

test_that("crukButton builds an action button with CRUK classes and its label", {
  html <- as.character(crukButton("my_btn", "Click me"))

  expect_match(html, "<button", fixed = TRUE)
  expect_match(html, 'id="my_btn"', fixed = TRUE)
  expect_match(html, "action-button", fixed = TRUE)
  expect_match(html, "cruk-btn", fixed = TRUE)
  expect_match(html, "cruk-btn-primary", fixed = TRUE)
  expect_match(html, "Click me", fixed = TRUE)
})

test_that("crukButton shows the label exactly once", {
  # The label is set manually after actionButton() is built; check it is not
  # duplicated, with and without an icon.
  plain <- as.character(crukButton("b", "Click me"))
  expect_equal(count_matches(plain, "Click me"), 1)

  with_icon <- as.character(crukButton("b", "Click me", icon = "share"))
  expect_equal(count_matches(with_icon, "Click me"), 1)
})

test_that("crukButton type and icon arguments are applied", {
  primary <- as.character(crukButton("b", "Go"))
  expect_match(primary, "cruk-btn-primary", fixed = TRUE)
  expect_false(grepl("material-symbols-sharp\"", primary, fixed = TRUE))

  secondary <- as.character(crukButton("b", "Go", type = "secondary", icon = "download"))
  expect_match(secondary, "cruk-btn-secondary", fixed = TRUE)
  expect_match(secondary, "cruk-btn-icon-secondary", fixed = TRUE)
  expect_match(secondary, "material-symbols-sharp", fixed = TRUE)
  expect_match(secondary, ">download<", fixed = TRUE)
})

test_that("crukButton loads the Material Symbols stylesheet and attaches the CSS dependency", {
  btn <- crukButton("b", "Go")
  expect_match(as.character(btn), "fonts.googleapis.com", fixed = TRUE)

  deps <- htmltools::findDependencies(btn)
  dep_names <- vapply(deps, function(d) d$name, character(1))
  expect_true("crukButton" %in% dep_names)

  stylesheets <- unlist(lapply(deps, function(d) d$stylesheet))
  expect_true("css/buttons.css" %in% stylesheets)
})

test_that("crukButton adds no wrapper when align is NULL (the default)", {
  html <- as.character(crukButton("b", "Go"))
  expect_false(grepl("flex-direction", html, fixed = TRUE))
  expect_false(grepl("align-items", html, fixed = TRUE))
})

test_that("crukButton alignment wraps the button in a flex container", {
  right <- as.character(crukButton("b", "Go", align = "right"))
  expect_match(right, "align-items: flex-end;", fixed = TRUE)

  left <- as.character(crukButton("b", "Go", align = "left"))
  expect_match(left, "align-items: flex-start;", fixed = TRUE)

  center <- as.character(crukButton("b", "Go", align = "center"))
  expect_match(center, wrapper_center, fixed = TRUE)
  expect_match(center, 'align-items: center;">\\s*<button')
})

test_that("crukButton only overrides width when it differs from the default", {
  expect_false(grepl("max-width", as.character(crukButton("b", "Go")), fixed = TRUE))
  expect_false(grepl("max-width", as.character(crukButton("b", "Go", width = "250px")), fixed = TRUE))
  expect_false(grepl("max-width", as.character(crukButton("b", "Go", width = 250)), fixed = TRUE))
  expect_false(grepl("max-width", as.character(crukButton("b", "Go", width = NULL)), fixed = TRUE))
})

test_that("crukButton custom widths are set on the button, not the wrapper", {
  px <- as.character(crukButton("b", "Go", width = "400px"))
  expect_match(px, '<button[^>]*style="[^"]*width: 400px')
  expect_match(px, "min-width: 400px", fixed = TRUE)
  expect_match(px, "max-width: 400px", fixed = TRUE)

  num <- as.character(crukButton("b", "Go", width = 400))
  expect_match(num, "max-width: 400px", fixed = TRUE)

  pct <- as.character(crukButton("b", "Go", width = "100%"))
  expect_match(pct, "max-width: 100%", fixed = TRUE)

  # width and align together: the wrapper carries alignment only
  both <- as.character(crukButton("b", "Go", width = "400px", align = "center"))
  expect_match(both, wrapper_center, fixed = TRUE)
  expect_match(both, '<button[^>]*style="[^"]*max-width: 400px')
})

test_that("crukButton keeps a user-supplied style alongside the width override", {
  # style alone passes through
  alone <- as.character(crukButton("b", "Go", style = "margin-top: 10px"))
  expect_match(alone, 'style="[^"]*margin-top: 10px[^"]*"')
  expect_false(grepl("width", alone, fixed = TRUE))

  # style plus width: the user's declaration must be terminated before ours starts
  both <- as.character(crukButton("b", "Go", width = "300px", style = "margin-top: 10px"))
  expect_match(both, "margin-top: 10px\\s*;\\s*width: 300px")
})

test_that("crukButton invalid input errors", {
  expect_error(crukButton("b", "Go", type = "tertiary"), "primary or secondary")
  expect_error(crukButton("b", "Go", icon = "banana"), "Available icons")
  expect_error(crukButton("b", ""), "label")
  expect_error(crukButton("b", "Go", align = "middle"), "align must be")
  expect_error(crukButton("b", "Go", width = "wide"))
})


# crukDownloadButton() ---------------------------------------------------------

test_that("crukDownloadButton builds a download link with CRUK classes and its label", {
  html <- as.character(crukDownloadButton("dl"))

  expect_match(html, 'id="dl"', fixed = TRUE)
  expect_match(html, "shiny-download-link", fixed = TRUE)
  expect_match(html, "cruk-btn", fixed = TRUE)
  expect_match(html, "cruk-btn-secondary", fixed = TRUE)
  expect_match(html, "Download data", fixed = TRUE)
})

test_that("crukDownloadButton shows the label exactly once", {
  plain <- as.character(crukDownloadButton("dl", text = "Get it", icon = NULL))
  expect_equal(count_matches(plain, "Get it"), 1)

  with_icon <- as.character(crukDownloadButton("dl", text = "Get it"))
  expect_equal(count_matches(with_icon, "Get it"), 1)
})

test_that("crukDownloadButton has a download icon by default and type/icon are applied", {
  default <- as.character(crukDownloadButton("dl"))
  expect_match(default, "material-symbols-sharp", fixed = TRUE)
  expect_match(default, "cruk-btn-icon-secondary", fixed = TRUE)
  expect_match(default, ">download<", fixed = TRUE)

  primary <- as.character(crukDownloadButton("dl", type = "primary", icon = "share"))
  expect_match(primary, "cruk-btn-primary", fixed = TRUE)
  expect_match(primary, "cruk-btn-icon-primary", fixed = TRUE)
  expect_match(primary, ">share<", fixed = TRUE)

  no_icon <- as.character(crukDownloadButton("dl", icon = NULL))
  expect_false(grepl("material-symbols-sharp\"", no_icon, fixed = TRUE))
})

test_that("crukDownloadButton loads the Material Symbols stylesheet and attaches the CSS dependency", {
  btn <- crukDownloadButton("dl")
  expect_match(as.character(btn), "fonts.googleapis.com", fixed = TRUE)

  deps <- htmltools::findDependencies(btn)
  dep_names <- vapply(deps, function(d) d$name, character(1))
  expect_true("crukButton" %in% dep_names)
})

test_that("crukDownloadButton aligns right by default and supports left and center", {
  default <- as.character(crukDownloadButton("dl"))
  expect_match(default, "align-items: flex-end;", fixed = TRUE)

  left <- as.character(crukDownloadButton("dl", align = "left"))
  expect_match(left, "align-items: flex-start;", fixed = TRUE)

  center <- as.character(crukDownloadButton("dl", align = "center"))
  expect_match(center, wrapper_center, fixed = TRUE)
  expect_match(center, 'align-items: center;">\\s*<a ')
})

test_that("crukDownloadButton only overrides width when it differs from the default", {
  expect_false(grepl("max-width", as.character(crukDownloadButton("dl")), fixed = TRUE))
  expect_false(grepl("max-width", as.character(crukDownloadButton("dl", width = "250px")), fixed = TRUE))
  expect_false(grepl("max-width", as.character(crukDownloadButton("dl", width = 250)), fixed = TRUE))
  expect_false(grepl("max-width", as.character(crukDownloadButton("dl", width = NULL)), fixed = TRUE))
})

test_that("crukDownloadButton custom widths are set on the button, not the wrapper", {
  px <- as.character(crukDownloadButton("dl", width = "400px"))
  expect_match(px, '<a [^>]*style="[^"]*width: 400px')
  expect_match(px, "min-width: 400px", fixed = TRUE)
  expect_match(px, "max-width: 400px", fixed = TRUE)

  num <- as.character(crukDownloadButton("dl", width = 400))
  expect_match(num, "max-width: 400px", fixed = TRUE)

  pct <- as.character(crukDownloadButton("dl", width = "100%"))
  expect_match(pct, "max-width: 100%", fixed = TRUE)

  both <- as.character(crukDownloadButton("dl", width = "400px", align = "center"))
  expect_match(both, wrapper_center, fixed = TRUE)
})

test_that("crukDownloadButton keeps a user-supplied style alongside the width override", {
  alone <- as.character(crukDownloadButton("dl", style = "margin-top: 10px"))
  expect_match(alone, 'style="[^"]*margin-top: 10px[^"]*"')
  expect_false(grepl("width", alone, fixed = TRUE))

  both <- as.character(
    crukDownloadButton("dl", width = "300px", style = "margin-top: 10px")
  )
  expect_match(both, "margin-top: 10px\\s*;\\s*width: 300px")
})

test_that("crukDownloadButton invalid input errors", {
  expect_error(crukDownloadButton("dl", type = "tertiary"), "primary or secondary")
  expect_error(crukDownloadButton("dl", icon = "banana"), "Available icons")
  expect_error(crukDownloadButton("dl", text = ""), "label")
  expect_error(crukDownloadButton("dl", align = "middle"), "right, left or center")
  expect_error(crukDownloadButton("dl", width = "wide"))
})


# crukRadioButton() ------------------------------------------------------------
# These cover behaviour that is unchanged by the width/align work, for completeness.

test_that("crukRadioButton wraps radioGroupButtons in a cruk-radio-btn container", {
  skip_if_not_installed("shinyWidgets")

  html <- as.character(
    crukRadioButton("rb", "Select a time period:", c("Daily", "Weekly", "Monthly"))
  )

  expect_match(html, "cruk-radio-btn", fixed = TRUE)
  expect_match(html, 'id="rb"', fixed = TRUE)
  expect_match(html, "Select a time period:", fixed = TRUE)
  expect_match(html, "Daily", fixed = TRUE)
  expect_match(html, "Weekly", fixed = TRUE)
  expect_match(html, "Monthly", fixed = TRUE)
})

test_that("crukRadioButton shows names of named choices and keeps their values", {
  skip_if_not_installed("shinyWidgets")

  html <- as.character(
    crukRadioButton("rb", "Data:", list("Donations" = "don", "Volunteers" = "vol"))
  )

  expect_match(html, "Donations", fixed = TRUE)
  expect_match(html, "Volunteers", fixed = TRUE)
  expect_match(html, 'value="don"', fixed = TRUE)
})

test_that("crukRadioButton applies extra classes and width", {
  skip_if_not_installed("shinyWidgets")

  extra <- as.character(crukRadioButton("rb", "x", c("A", "B"), class = "my-extra"))
  expect_match(extra, "cruk-radio-btn", fixed = TRUE)
  expect_match(extra, "my-extra", fixed = TRUE)

  wide <- as.character(crukRadioButton("rb", "x", c("A", "B"), width = "300px"))
  expect_match(wide, "300px", fixed = TRUE)
})

test_that("crukRadioButton accepts a NULL label and attaches its CSS dependency", {
  skip_if_not_installed("shinyWidgets")

  expect_error(crukRadioButton("rb", NULL, c("A", "B")), NA)

  deps <- htmltools::findDependencies(crukRadioButton("rb", "x", c("A", "B")))
  dep_names <- vapply(deps, function(d) d$name, character(1))
  expect_true("crukRadioButton" %in% dep_names)
})
