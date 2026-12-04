#' Create a CRUK-branded action button
#'
#' This function creates a Cancer Research UK branded action button for Shiny
#' applications. It wraps \code{shiny::actionButton()} with CRUK-specific styling
#' and optional Google Material Symbols icons.
#'
#' @param inputId The \code{input} slot that will be used to access the value.
#' @param text The button label text to display.
#' @param type Character string specifying button style. Either \code{"primary"}
#'   (default, magenta background) or \code{"secondary"} (white background with
#'   magenta border).
#' @param icon Optional character string specifying which Google Material Symbol
#'   to display. Must be one of: \code{"upload_file"}, \code{"download"},
#'   \code{"check_circle"}, \code{"open_in_new"}, \code{"content_copy"},
#'   \code{"mail"}, or \code{"share"}. Default is \code{NULL} (no icon).
#' @param align Optional character string. Horizontal alignment of the button
#'   within its container: \code{"right"}, \code{"left"} or \code{"center"}.
#'   The default, \code{NULL}, adds no wrapper element and leaves placement to
#'   the surrounding layout.
#' @param width Width of the button. A CSS length such as \code{"300px"} or
#'   \code{"100\%"}, or a number (treated as pixels). The default,
#'   \code{"250px"}, keeps the standard CRUK button sizing (as wide as the
#'   label, between 160px and 250px). Any other value sets an exact width.
#'   Note that this argument is handled by \code{crukButton()} itself and is
#'   not passed on to \code{shiny::actionButton()}.
#' @param ... Additional arguments passed to \code{shiny::actionButton()}.
#'
#' @return A Shiny action button tag with CRUK branding and attached CSS/icon
#'   dependencies.
#'
#' @export
#'
#' @examples
#' if (interactive()) {
#'   library(shiny)
#'
#'   ui <- fluidPage(
#'     crukButton("btn1", "Primary Button", type = "primary"),
#'     crukButton("btn2", "Share", icon = "share"),
#'     crukButton("btn3", "Wide, centred", width = "400px", align = "center")
#'   )
#'
#'   server <- function(input, output, session) {
#'     observeEvent(input$btn1, {
#'       print("Button clicked!")
#'     })
#'   }
#'
#'   shinyApp(ui, server)
#' }
crukButton <- function(inputId,
                       text,
                       type = "primary",
                       icon = NULL,
                       align = NULL,
                       width = "250px",
                       ...) {
  # Validation checks
  if (!type %in% c("primary", "secondary")) {
    stop("type must be primary or secondary")
  }
  if (!is.null(icon) && !icon %in% c(
    "upload_file", "download", "check_circle", "open_in_new", "content_copy", "mail", "share"
  )) {
    stop("Available icons are: upload_file, download, check_circle, open_in_new, content_copy, mail, or share.")
  }
  if (text == "") {
    stop("You need to give your button a label via the text argument!")
  }
  if (!is.null(align) && !align %in% c("right", "left", "center")) {
    stop("align must be NULL, right, left or center")
  }

  # NULL when no override is needed (default width)
  width_style <- cruk_button_width_style(width)

  # Dependencies
  css <- htmltools::htmlDependency(
    name = "crukButton",
    version = get_pkg_version(),
    src = "www",
    package = "shinyCRUK",
    stylesheet = "css/buttons.css",
    all_files = TRUE
  )
  googleSymbols <- htmltools::tags$link(
    href = "https://fonts.googleapis.com/css2?family=Material+Symbols+Sharp:opsz,wght,FILL,GRAD@20..48,100..700,0..1,-50..200",
    rel = "stylesheet"
  )

  # Create button with empty label or just the text
  button <- shiny::actionButton(
    inputId = inputId,
    label = NULL,  # If you set the label here then it ends up being duplicated
    class = c(paste0("cruk-btn-", type), "cruk-btn"),
    ...
  )

  # Build the button content
  if (!is.null(icon)) {
    icon_html <- htmltools::tags$span(
      class = c("material-symbols-sharp", paste0("cruk-btn-icon-", type)),
      icon
    )
    button$children[[2]] <- htmltools::tagList(text, " ", icon_html)
  } else {
    button$children[[2]] <- text
  }

  # Width override (only when the user asked for a non-default width)
  if (!is.null(width_style)) {
    button <- htmltools::tagAppendAttributes(button, style = width_style)
  }

  # Optional alignment wrapper. With align = NULL the output is unchanged.
  if (!is.null(align)) {
    button <- cruk_align_wrapper(button, align)
  }

  # Attach the Google Symbols dependency and return
  htmltools::tagList(
    googleSymbols,
    htmltools::attachDependencies(button, css)
  )
}


#' Create a CRUK-branded radio button group
#'
#' This function creates a Cancer Research UK branded radio button selector.
#' It wraps \code{shinyWidgets::radioGroupButtons()} with CRUK-specific
#' styling to match the helix design system.
#'
#' @param inputId The unique identifier for the radio button.
#' @param label Display label for the radio button group.
#' @param choices List of values to select from. If elements of the list are
#'   named, then the names rather than the values are displayed to the user.
#'   Can be a vector or a named list.
#' @param width The width of the input group. Can be specified in pixels
#'   (e.g., \code{"400px"}), percentage (e.g., \code{"100\%"}), or \code{NULL}
#'   (default) for automatic width.
#' @param class Additional CSS classes to apply to the radio button container.
#'   Optional parameter for custom styling.
#' @param ... Additional arguments passed to
#'   \code{shinyWidgets::radioGroupButtons()}.
#'
#' @return A Shiny radio button group tag with CRUK branding and attached CSS
#'   dependencies.
#'
#' @details
#' The function automatically applies CRUK brand styling through the
#' \code{css/buttons.css} stylesheet.
#'
#' @section Dependencies:
#' This function requires the \code{shinyWidgets} package to be installed and
#' loaded, as it wraps \code{shinyWidgets::radioGroupButtons()}.
#'
#' @seealso
#' \code{\link{crukButton}} for creating CRUK-branded action buttons.
#' \code{\link[shinyWidgets]{radioGroupButtons}} for the underlying widget.
#'
#' @export
#'
#' @examples
#' if (interactive()) {
#'   library(shiny)
#'   library(shinyWidgets)
#'
#'   ui <- fluidPage(
#'     # Basic usage
#'     crukRadioButton(
#'       inputId = "filter1",
#'       label = "Select a time period:",
#'       choices = c("Daily", "Weekly", "Monthly", "Yearly")
#'     ),
#'
#'     # With named choices
#'     crukRadioButton(
#'       inputId = "filter2",
#'       label = "Choose data type:",
#'       choices = list(
#'         "Donations" = "don",
#'         "Volunteers" = "vol",
#'         "Events" = "evt"
#'       )
#'     ),
#'
#'     # Non-justified buttons with custom width
#'     crukRadioButton(
#'       inputId = "filter3",
#'       label = "Select option:",
#'       choices = c("Yes", "No", "Maybe"),
#'       width = "300px",
#'       justified = FALSE
#'     ),
#'
#'     # Without label
#'     crukRadioButton(
#'       inputId = "filter4",
#'       label = NULL,
#'       choices = c("Option A", "Option B", "Option C")
#'     )
#'   )
#'
#'   server <- function(input, output, session) {
#'     # Access the selected value
#'     observeEvent(input$filter1, {
#'       print(paste("Selected:", input$filter1))
#'     })
#'   }
#'
#'   shinyApp(ui, server)
#' }
crukRadioButton <- function(inputId, label, choices, width = NULL, class = "", ...) {
  # Dependencies
  css <- htmltools::htmlDependency(
    name = "crukRadioButton",
    version = get_pkg_version(),
    src = "www",
    package = "shinyCRUK",
    stylesheet = "css/buttons.css",
    all_files = TRUE
  )

  radioButton <- htmltools::div(
    class = c("cruk-radio-btn", class),
    shinyWidgets::radioGroupButtons(
      inputId = inputId,
      label = label,
      choices = choices,
      width = width,
      # justified = TRUE,
      ...
    )
  )

  htmltools::attachDependencies(radioButton, css)
}


#' Create a CRUK-branded download button
#'
#' This function creates a Cancer Research UK branded download button for Shiny
#' applications. It wraps \code{shiny::downloadButton()} with CRUK-specific
#' styling and optional Google Material Symbols icons.
#'
#' @param outputId The name of the output slot that the download handler uses.
#' @param text The button label text to display. Default is "Download data"
#' @param type Character string specifying button style. Either \code{"primary"}
#'   (magenta background) or \code{"secondary"} (default, white background with
#'   magenta border).
#' @param icon Optional character string specifying which Google Material Symbol
#'   to display. Must be one of: \code{"upload_file"}, \code{"download"},
#'   \code{"check_circle"}, \code{"open_in_new"}, \code{"content_copy"},
#'   \code{"mail"}, or \code{"share"}. Default is \code{"download"}.
#' @param align Character string. Horizontal alignment of the button within its
#'   container. One of \code{"right"} (default), \code{"left"} or
#'   \code{"center"}.
#' @param width Width of the button. A CSS length such as \code{"300px"} or
#'   \code{"100\%"}, or a number (treated as pixels). The default,
#'   \code{"250px"}, keeps the standard CRUK button sizing (as wide as the
#'   label, between 160px and 250px). Any other value sets an exact width.
#' @param ... Additional arguments passed to \code{shiny::downloadButton()}.
#'
#' @return A Shiny download button tag with CRUK branding and attached CSS/icon
#'   dependencies.
#'
#' @export
#'
#' @examples
#' if (interactive()) {
#'   library(shiny)
#'
#'   ui <- fluidPage(
#'     crukDownloadButton(
#'       "downloadDemoData",
#'       "Download data",
#'       type = "secondary",
#'       icon = "download",
#'       width = "400px",
#'       align = "center"
#'     )
#'   )
#'
#'   server <- function(input, output, session) {
#'     output$downloadDemoData <- downloadHandler(
#'       filename = function() {
#'         paste0("mtcars_", Sys.Date(), ".csv")
#'       },
#'       content = function(file) {
#'         write.csv(mtcars, file, row.names = FALSE)
#'       }
#'     )
#'   }
#'
#'   shinyApp(ui, server)
#' }
crukDownloadButton <- function(outputId,
                               text = "Download data",
                               type = "secondary",
                               icon = "download",
                               align = "right",
                               width = "250px",
                               ...) {

  # Validation checks
  if (!type %in% c("primary", "secondary")) {
    stop("type must be primary or secondary")
  }

  if (!is.null(icon) && !icon %in% c(
    "upload_file",
    "download",
    "check_circle",
    "open_in_new",
    "content_copy",
    "mail",
    "share"
  )) {
    stop(
      "Available icons are: upload_file, download, check_circle, ",
      "open_in_new, content_copy, mail, or share."
    )
  }

  if (text == "") {
    stop("You need to give your button a label via the text argument! How about 'Download data'?")
  }

  if (!align %in% c("right", "left", "center")) {
    stop("align must be right, left or center")
  }

  # NULL when no override is needed (default width)
  width_style <- cruk_button_width_style(width)

  # Dependencies
  css <- htmltools::htmlDependency(
    name = "crukButton",
    version = get_pkg_version(),
    src = "www",
    package = "shinyCRUK",
    stylesheet = "css/buttons.css",
    all_files = TRUE
  )

  googleSymbols <- htmltools::tags$link(
    href = "https://fonts.googleapis.com/css2?family=Material+Symbols+Sharp:opsz,wght,FILL,GRAD@20..48,100..700,0..1,-50..200",
    rel = "stylesheet"
  )

  # Create button
  button <- shiny::downloadButton(
    outputId = outputId,
    icon = NULL,
    label = NULL,
    class = c(
      paste0("cruk-btn-", type),
      "cruk-btn"
    ),
    ...
  )

  # Build button content
  if (!is.null(icon)) {

    icon_html <- htmltools::tags$span(
      class = c(
        "material-symbols-sharp",
        paste0("cruk-btn-icon-", type)
      ),
      icon
    )

    button$children[[2]] <- htmltools::tagList(
      text,
      " ",
      icon_html
    )

  } else {

    button$children[[2]] <- text

  }

  # Width override (only when the user asked for a non-default width)
  if (!is.null(width_style)) {
    button <- htmltools::tagAppendAttributes(button, style = width_style)
  }

  # Alignment wrapper
  wrapper <- cruk_align_wrapper(button, align)

  # Attach dependencies
  htmltools::tagList(
    googleSymbols,
    htmltools::attachDependencies(wrapper, css)
  )
}


#' Inline width style for CRUK buttons
#'
#' Returns `NULL` when no override is needed (`width` is `NULL` or the default
#' `"250px"`, in which case the sizing in `buttons.css` applies). Otherwise
#' returns a style string that fixes the width exactly. `min-width` and
#' `max-width` are set too, because `.cruk-btn` sets `min-width: 160px` and
#' `max-width: 250px`, which would otherwise stop other widths taking effect.
#'
#' @param width A CSS length, a number (pixels), or `NULL`.
#' @return A string, or `NULL`.
#' @noRd
cruk_button_width_style <- function(width) {
  if (is.null(width)) {
    return(NULL)
  }

  # Numbers become "<n>px"; invalid CSS units raise an error
  width <- shiny::validateCssUnit(width)

  if (identical(width, "250px")) {
    return(NULL)
  }

  # Leading semi-colon because of how tagAppendAttributes functions
  paste0(
    "; width: ", width, "; ",
    "min-width: ", width, "; ",
    "max-width: ", width, ";"
  )
}


#' Wrap a CRUK button in a flex container that aligns it horizontally
#'
#' @param button A shiny tag.
#' @param align One of `"right"`, `"left"` or `"center"` (already validated).
#' @return A `div` tag containing `button`.
#' @noRd
cruk_align_wrapper <- function(button, align) {
  align_items <- switch(
    align,
    right  = "flex-end",
    left   = "flex-start",
    center = "center"
  )

  htmltools::tags$div(
    style = paste0(
      "display: flex; flex-direction: column; align-items: ", align_items, ";"
    ),
    button
  )
}
