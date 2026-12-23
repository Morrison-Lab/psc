#' One-argument-per-line linter
#'
#' Flags a call with two or more named arguments when two of its arguments
#' share a line, as in `read_csv(file = path, show_col_types = FALSE)`.
#' Put each argument on its own line instead:
#'
#' ```r
#' read_csv(
#'   file = path,
#'   show_col_types = FALSE
#' )
#' ```
#'
#' See psc's coding-style rule, Name Function Arguments:
# nolint next: line_length_linter. A URL cannot wrap.
#' <https://morrison-lab.github.io/psc/chapters/coding-style.html#sec-name-arguments>.
#'
#' Not flagged:
#' - a call with fewer than two named arguments, such as `head(data, 1)`,
#'   `c(1, 2, 3)` or `mean(x, na.rm = TRUE)`;
#' - a multi-line `{` block, or a function or formula with a multi-line `{`
#'   body, that
#'   starts on the line of the argument before it, as in
#'   `tryCatch(expr = f(), error = function(e) {`;
#' - a function definition or a `[` subset, which are not calls.
#'
#' Each call gets at most one lint, on the first argument that shares a line
#' with the argument before it.
#'
#' @return A [lintr::Linter()] object.
#' @export
one_argument_per_line_linter <- function() {
  xpath <- one_argument_per_line_xpath()
  flag_message <- paste(
    "Put each argument on its own line",
    "in a call with two or more named arguments."
  )

  lintr::Linter(function(source_expression) {
    if (!lintr::is_lint_level(source_expression, "expression")) {
      return(list())
    }

    xml <- source_expression$xml_parsed_content
    nodes <- xml2::xml_find_all(xml, xpath)

    lintr::xml_nodes_to_lints(
      nodes,
      source_expression = source_expression,
      lint_message = flag_message,
      type = "style"
    )
  })
}
