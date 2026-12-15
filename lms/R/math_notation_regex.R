#' Backticked math-notation object-name regex
#'
#' Builds the regex that lets an object carry the name of the quantity it
#' holds, written as in the math: `` `Pr(y)` ``, `` `Pr(x1 | y)` ``.
#' lintr strips the backticks before matching, so the pattern is a letter
#' or underscore-separated word followed by a parenthesized argument list.
#' Only a backticked name can hold parentheses, so a plain name never
#' matches.
#'
#' @return A single regular-expression string.
#' @noRd
math_notation_regex <- function() {
  "^[A-Za-z][A-Za-z0-9_]*\\([^()]+\\)$"
}
