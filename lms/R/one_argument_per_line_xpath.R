#' XPath for the first argument that shares a line with the one before it
#'
#' @return An XPath string.
#' @noRd
one_argument_per_line_xpath <- function() {
  # EQ_SUB is the `=` of a named argument (a definition has EQ_FORMALS);
  # `"{x}" := value` names an argument too, in tidy evaluation
  named_call <- paste0(
    "//expr[OP-LEFT-PAREN and ",
    "count(EQ_SUB | expr/LEFT_ASSIGN[text() = ':=']) >= 2]"
  )
  next_token <- "following-sibling::*[not(self::COMMENT)][1]"
  previous_token <- "preceding-sibling::*[not(self::COMMENT)][1]"

  # an unnamed argument is its own value; a named one has it after the `=`
  is_block <- paste0(
    "[@line2 > @line1]",
    "[OP-LEFT-BRACE or ",
    "((FUNCTION or OP-LAMBDA or OP-TILDE) and expr[last()]/OP-LEFT-BRACE)]"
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
