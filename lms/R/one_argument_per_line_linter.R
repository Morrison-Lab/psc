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
#' - a multi-line `{` block, or a function with a multi-line `{` body, that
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

#' XPath for the first argument that shares a line with the one before it
#'
#' @return An XPath string.
#' @noRd
one_argument_per_line_xpath <- function() {
  # EQ_SUB is the `=` of a named argument; a definition has EQ_FORMALS
  named_call <- "//expr[OP-LEFT-PAREN and count(EQ_SUB) >= 2]"
  next_token <- "following-sibling::*[not(self::COMMENT)][1]"
  previous_token <- "preceding-sibling::*[not(self::COMMENT)][1]"

  # an unnamed argument is its own value; a named one has it after the `=`
  is_block <- paste0(
    "[@line2 > @line1]",
    "[OP-LEFT-BRACE or ",
    "((FUNCTION or OP-LAMBDA) and expr[last()]/OP-LEFT-BRACE)]"
  )
  starts_block <- paste0(
    next_token, "[self::expr", is_block, "]",
    " or ",
    next_token, "/following-sibling::*[1][self::EQ_SUB]",
    "/following-sibling::expr[1]", is_block
  )

  shares_line <- paste0(
    "[@line1 = ", previous_token, "/@line2]",
    "[@line1 = ", next_token, "[not(self::OP-RIGHT-PAREN)]/@line1]",
    "[not(", starts_block, ")]"
  )
  paste0(named_call, "/OP-COMMA", shares_line, "[1]/", next_token)
}
