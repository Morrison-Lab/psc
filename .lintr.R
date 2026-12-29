# define snake_case with uppercase acronyms and digits allowed, the same
# pattern as lms/R/snake_case_acros_regex.R;
# see https://github.com/r-lib/lintr/issues/2844 for details:
withr::local_package("rex")
snake_case_ACROs1 <- rex::rex(
  start,
  maybe("."),
  list(lower, zero_or_more(one_of(lower, digit))) %or%
    list(upper, zero_or_more(one_of(upper, digit)), maybe("s", zero_or_more(digit))),
  zero_or_more(
    "_",
    some_of(lower, digit) %or%
      list(some_of(upper, digit), maybe("s", zero_or_more(digit)))
  ),
  end
)

linters <- lintr::linters_with_defaults(
  return_linter = NULL,
  trailing_whitespace_linter = NULL,
  lintr::pipe_consistency_linter(pipe = "|>"),
  lintr::object_name_linter(
    regexes = c(snake_case_ACROs1 = snake_case_ACROs1)
  )
)

# prevent warnings from lintr::read_settings:
rm(snake_case_ACROs1)
exclusions <- list(
  `data-raw` = list(
    pipe_consistency_linter = Inf
  ),
  # Mermaid diagram chunks are not R code; the lab manual excluded this
  # page for the same reason.
  "chapters/quarto/_mermaid-diagrams.qmd" = Inf,
  # lms/ is its own R package, linted as a package with its own
  # lms::default_linters() by the lint-lms job in lint-project.yaml.
  "lms" = Inf
)
