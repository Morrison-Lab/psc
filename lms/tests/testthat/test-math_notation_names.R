lint_names <- function(code) {
  lintr::lint(
    text = code,
    linters = list(
      lintr::object_name_linter(
        regexes = c(
          snake_case_ACROs1 = lms:::snake_case_acros_regex(),
          math_notation = lms:::math_notation_regex()
        )
      )
    )
  )
}

test_that("backticked math-notation names pass", {
  expect_length(lint_names("`Pr(y)` <- 1\n"), 0)
  expect_length(lint_names("`Pr(x1 | y)` <- 1\n"), 0)
  expect_length(lint_names("`E(y | x)` <- 1\n"), 0)
})

test_that("default_linters accepts them too", {
  lints <- lintr::lint(
    text = "`Pr(y)` <- 1\n",
    linters = lms::default_linters()
  )
  linters_hit <- vapply(lints, \(l) l$linter, character(1))
  expect_false("object_name_linter" %in% linters_hit)
})

test_that("ordinary bad names still fail", {
  expect_length(lint_names("BadName <- 1\n"), 1)
  expect_length(lint_names("`my var` <- 1\n"), 1)
  expect_length(lint_names("`Pr()` <- 1\n"), 1)
})

test_that("the argument boundary is pinned", {
  expect_length(lint_names("`Pr(f(x))` <- 1\n"), 1)
  expect_length(lint_names("`Pr( )` <- 1\n"), 1)
  expect_length(lint_names("`Pr(x)(y)` <- 1\n"), 1)
})
