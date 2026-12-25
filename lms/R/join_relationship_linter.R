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
#' and a many-to-many match gives at most a warning.
#' See psc's coding-style rule, Joining data frames:
# nolint next: line_length_linter. A URL cannot wrap.
#' <https://morrison-lab.github.io/psc/chapters/coding-style.html#sec-join-relationship>.
#'
#' Not flagged:
#' - `semi_join()` and `anti_join()`, which only filter rows;
#' - a call that forwards `...`, which could supply `relationship`;
#' - a join from another package, such as `other::left_join()`;
#' - a method, such as `x$left_join()`;
#' - a join that is passed by name, as in `purrr::reduce(tables, left_join)`
#'   or `do.call(left_join, args)`;
#' - an explicit `relationship = NULL`, which turns the check off.
#'
#' The linter cannot tell a database table or a dtplyr table from a data frame.
#' dbplyr rejects every `relationship` but "many-to-many",
#' and dtplyr ignores the argument without a message.
#' Exclude a join of either kind with a nolint comment,
#' and check for repeated keys with `dplyr::count()` instead.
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
