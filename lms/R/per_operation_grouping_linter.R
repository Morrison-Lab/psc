#' Per-operation grouping linter
#'
#' Flags a `group_by()` whose grouping feeds exactly one verb before
#' `ungroup()`, as in
#' `df |> group_by(g) |> summarise(m = mean(x)) |> ungroup()`.
#' Group that one operation with the verb's `.by` argument instead,
#' and drop `group_by()` and `ungroup()`:
#' `df |> summarise(m = mean(x), .by = g)`.
#' See psc's coding-style rule, Prefer Per-Operation Grouping:
# nolint next: line_length_linter. A URL cannot wrap.
#' <https://morrison-lab.github.io/psc/chapters/coding-style.html#sec-per-operation-grouping>.
#'
#' The verbs and their replacements:
#' - `mutate()`, `summarise()`/`summarize()`, `reframe()`, `filter()`,
#'   `filter_out()` and `slice()`: move the grouping into `.by =`.
#' - `slice_head()`, `slice_tail()`, `slice_min()`, `slice_max()` and
#'   `slice_sample()`: move it into `by =`, which these verbs spell without
#'   the dot.
#' - `group_modify()`, which has no `.by`: use
#'   `reframe(.by = ..., f(pick(everything())))`.
#'
#' `group_by()` sorts the groups, while `.by` keeps them in order of first
#' appearance, so a summary's row order can change.
#'
#' Both the base pipe (`|>`) and the magrittr pipe (`%>%`) are matched, with
#' the data piped into `group_by()` or passed as its first argument.
#' Not flagged: a `group_by()` with `.add` or `.drop`, which `.by` cannot
#' express; an `ungroup()` given columns, which keeps some grouping; a chain
#' with no `ungroup()`, where the grouping may be meant to persist; and
#' nested calls such as `ungroup(mutate(group_by(df, g), ...))`, which
#' [nested_call_linter()] flags.
#'
#' @param by_verbs Names of verbs whose per-operation grouping argument is
#'   `.by`.
#' @param by_no_dot_verbs Names of verbs whose per-operation grouping
#'   argument is `by`.
#' @return A [lintr::Linter()] object.
#' @export
per_operation_grouping_linter <- function(
  by_verbs = c(
    "mutate", "summarise", "summarize", "reframe", "filter", "filter_out",
    "slice"
  ),
  by_no_dot_verbs = c(
    "slice_head", "slice_tail", "slice_min", "slice_max", "slice_sample"
  )
) {
  verbs <- c(by_verbs, by_no_dot_verbs, "group_modify")
  xpath <- per_operation_grouping_xpath(verbs)

  lintr::Linter(function(source_expression) {
    no_lints <- list()
    not_expression_level <- !lintr::is_lint_level(
      source_expression,
      "expression"
    )
    if (not_expression_level) {
      return(no_lints)
    }
    verb_calls <- xml2::xml_find_all(
      source_expression$xml_parsed_content,
      xpath
    )
    verb_names <- xml2::xml_find_chr(
      verb_calls,
      "string(expr[1]/SYMBOL_FUNCTION_CALL)"
    )
    group_calls <- lapply(verb_calls, grouping_call)
    messages <- lapply(
      verb_names,
      per_operation_grouping_message,
      by_no_dot_verbs = by_no_dot_verbs
    )
    shared_args <- list(
      source_expression = source_expression,
      type = "warning"
    )
    lints <- Map(
      lintr::xml_nodes_to_lints,
      group_calls,
      lint_message = messages,
      MoreArgs = shared_args
    )
    unname(lints)
  })
}

#' XPath predicate: the node is a call to one of the named functions
#'
#' Matches `f(...)` and `pkg::f(...)` alike.
#'
#' @param names Function names.
#' @return An XPath predicate, in brackets.
#' @noRd
call_to <- function(names) {
  quoted <- paste0("text() = '", names, "'")
  matching <- paste(quoted, collapse = " or ")
  paste0("[OP-LEFT-PAREN][expr[1]/SYMBOL_FUNCTION_CALL[", matching, "]]")
}

#' XPath for a verb fed by `group_by()` and followed by a bare `ungroup()`
#'
#' The parse tree of `a |> b() |> c()` nests to the left:
#' `expr(expr(a |> b()) |> c())`.
#' So the verb call is the right-hand side of a pipe whose left-hand side is
#' the `group_by()` call, or a pipe ending in one, and that whole pipe is the
#' left-hand side of a pipe into `ungroup()`.
#'
#' @param verbs Names of the verbs to match.
#' @return An XPath selecting the verb's call node.
#' @noRd
per_operation_grouping_xpath <- function(verbs) {
  pipe <- "self::PIPE or self::SPECIAL[text() = '%>%']"
  piped <- paste0(
    "[expr[1]/following-sibling::*[not(self::COMMENT)][1][", pipe, "]]"
  )
  is_group_by <- call_to("group_by")
  is_ungroup <- call_to("ungroup")
  is_verb <- call_to(verbs)
  group_by_call <- paste0(
    "self::expr", is_group_by,
    "[not(SYMBOL_SUB[text() = '.add' or text() = '.drop'])]"
  )
  bare_ungroup <- paste0("expr[2]", is_ungroup, "[count(expr) = 1]")
  lhs_is_grouped <- paste0(
    "[preceding-sibling::expr[1][", group_by_call,
    " or (self::expr", piped, "/expr[2][", group_by_call, "])]]"
  )
  paste0(
    "//expr", piped, "[", bare_ungroup, "]",
    "/expr[1]", piped,
    "/expr[2]", is_verb, lhs_is_grouped
  )
}

#' The `group_by()` call that feeds a matched verb
#'
#' @param verb_call The verb's call node, as matched by
#'   `per_operation_grouping_xpath()`.
#' @return The `group_by()` call node.
#' @noRd
grouping_call <- function(verb_call) {
  lhs <- xml2::xml_find_first(verb_call, "preceding-sibling::expr[1]")
  lhs_is_call <- xml2::xml_find_lgl(lhs, "boolean(OP-LEFT-PAREN)")
  if (lhs_is_call) {
    return(lhs)
  }
  xml2::xml_find_first(lhs, "expr[2]")
}

#' Lint message for one matched verb
#'
#' @param verb The verb's name.
#' @param by_no_dot_verbs Names of verbs whose grouping argument is `by`.
#' @return A string.
#' @noRd
per_operation_grouping_message <- function(verb, by_no_dot_verbs) {
  is_group_modify <- verb == "group_modify"
  if (is_group_modify) {
    lint_text <- paste(
      "Use reframe(.by = ..., f(pick(everything()))) instead of",
      "group_by() |> group_modify() |> ungroup()."
    )
    return(lint_text)
  }
  no_dot <- verb %in% by_no_dot_verbs
  by_arg <- if (no_dot) "by" else ".by"
  template <- paste(
    "Group this one %s() with its `%s` argument",
    "instead of group_by() ... ungroup()."
  )
  lint_text <- sprintf(template, verb, by_arg)
  return(lint_text)
}
