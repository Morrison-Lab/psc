#' Whether a join call leaves out `relationship`
#'
#' `relationship` comes after `...` in dplyr's joins,
#' so it can be neither positional nor partially named.
#'
#' @inheritParams match_expectation_args
#' @return `TRUE` when the call neither names `relationship` nor forwards
#'   `...`.
#' @noRd
omits_relationship_arg <- function(call) {
  slots <- call_arg_slots(call)
  arg_names <- vapply(slots, function(slot) slot$name, character(1))
  arg_texts <- vapply(slots, function(slot) slot$text, character(1))
  !("relationship" %in% arg_names || "..." %in% arg_texts)
}
