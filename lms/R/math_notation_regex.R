#' Backticked math-notation object-name regex
#'
#' Builds the regex that lets an object carry the name of the quantity it
#' holds, written as in the math: `` `Pr(y)` ``, `` `Pr(x1 | y)` ``.
#' lintr strips the backticks before matching.
#' The pattern is a name that starts with a letter,
#' continues with letters, digits or underscores,
#' and is followed by one parenthesized argument list.
#' The arguments contain no parentheses and at least one non-blank character.
#' Only a backticked name can hold parentheses, so a plain name never
#' matches.
#'
#' @return A single regular-expression string.
#' @noRd
math_notation_regex <- function() {
  "^[A-Za-z][A-Za-z0-9_]*\\([^()]*[^()[:space:]][^()]*\\)$"
}
