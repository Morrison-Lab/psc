#' snake_case object-name regex (uppercase acronyms and digits allowed)
#'
#' Builds the regex used by the object-name linter. A name is one or more
#' segments joined by single underscores, with an optional leading dot. Each
#' segment is all lowercase, or an uppercase acronym with an optional plural
#' `s` (`IDs`), and may hold digits anywhere (`ab507bs`, `T2D`, `2017`). The
#' name itself cannot start with a digit, because R would not parse it.
#' See <https://github.com/r-lib/lintr/issues/2844> for background.
#'
#' Constructed with `rex::rex()`, which evaluates its arguments in an
#' environment that registers the rex shortcuts (`start`, `upper`, `digit`,
#' `%or%`, ...), so the package does **not** need to attach rex.
#'
#' @return A single regular-expression string.
#' @noRd
snake_case_acros_regex <- function() {
  rex::rex(
    start,
    maybe("."),
    list(lower, zero_or_more(one_of(lower, digit))) %or%
      list(
        upper,
        zero_or_more(one_of(upper, digit)),
        maybe("s", zero_or_more(digit))
      ),
    zero_or_more(
      "_",
      some_of(lower, digit) %or%
        list(some_of(upper, digit), maybe("s", zero_or_more(digit)))
    ),
    end
  )
}
