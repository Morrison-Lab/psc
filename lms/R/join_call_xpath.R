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
    "[expr[1][not(OP-DOLLAR)][not(SYMBOL_PACKAGE[text() != 'dplyr'])]",
    "/SYMBOL_FUNCTION_CALL[", matching, "]]"
  )
}
