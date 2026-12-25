#' Join relationship linter
#'
#' Flags a dplyr mutating join (`left_join()`, `right_join()`,
#' `inner_join()` or `full_join()`) that does not set `relationship`,
#' as in `left_join(visits, participants, by = "id")`.
#' State how many rows you expect to match instead:
#'
#' ```r
#' left_join(
#'   visits,
#'   participants,
#'   by = "id",
#'   relationship = "many-to-one"
#' )
#' ```
#'
#' dplyr then stops with an error when the data break that expectation.
#' Without `relationship`, a one-to-many match adds rows silently,
#' and a many-to-many match gives only a warning.
#' See psc's coding-style rule, Joining data frames:
# nolint next: line_length_linter. A URL cannot wrap.
#' <https://morrison-lab.github.io/psc/chapters/coding-style.html#sec-join-relationship>.
#'
#' Not flagged:
#' - `semi_join()` and `anti_join()`, which only filter rows;
#' - a call that forwards `...`, which could supply `relationship`;
#' - a join from another package, such as `other::left_join()`.
#'
#' The linter cannot tell a database table from a data frame.
#' dbplyr rejects every `relationship` but "many-to-many",
#' so mark a join of database tables `# nolint: join_relationship_linter.`
#'
#' @param joins Names of the join functions to check.
#' @return A [lintr::Linter()] object.
#' @export
join_relationship_linter <- function(
  joins = c("left_join", "right_join", "inner_join", "full_join")
) {
  xpath <- join_call_xpath(joins)

  lintr::Linter(function(source_expression) {
    if (!lintr::is_lint_level(source_expression, "expression")) {
      return(list())
    }

    join_calls <- xml2::xml_find_all(
      source_expression$xml_parsed_content,
      xpath
    )
    omits_relationship <- vapply(
      join_calls,
      omits_relationship_arg,
      logical(1)
    )

    lintr::xml_nodes_to_lints(
      join_calls[omits_relationship],
      source_expression = source_expression,
      lint_message = paste(
        "Set `relationship` in this join, such as \"many-to-one\",",
        "so an unexpected match is an error."
      ),
      type = "warning"
    )
  })
}

#' XPath for calls to the named dplyr joins
#'
#' @param joins Names of the join functions.
#' @return An XPath selecting each call written bare or as `dplyr::`.
#' @noRd
join_call_xpath <- function(joins) {
  quoted <- paste0("text() = '", joins, "'")
  matching <- paste(quoted, collapse = " or ")
  paste0(
    "//expr[OP-LEFT-PAREN]",
    "[expr[1][not(SYMBOL_PACKAGE[text() != 'dplyr'])]",
    "/SYMBOL_FUNCTION_CALL[", matching, "]]"
  )
}

#' Whether a join call leaves out `relationship`
#'
#' `relationship` comes after `...` in dplyr's joins,
#' so it can be neither positional nor partially named.
#'
#' @param call The call's `expr` node in lintr's XML parse tree.
#' @return `TRUE` when the call neither names `relationship` nor forwards
#'   `...`.
#' @noRd
omits_relationship_arg <- function(call) {
  slots <- call_arg_slots(call)
  arg_names <- vapply(slots, function(slot) slot$name, character(1))
  arg_texts <- vapply(slots, function(slot) slot$text, character(1))
  !("relationship" %in% arg_names || "..." %in% arg_texts)
}
