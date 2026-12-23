lint_message <- "Put each argument on its own line"

expect_flagged <- function(code) {
  lintr::expect_lint(
    content = code,
    checks = lint_message,
    linters = one_argument_per_line_linter()
  )
}

expect_unflagged <- function(code) {
  lintr::expect_no_lint(
    content = code,
    linters = one_argument_per_line_linter()
  )
}

test_that("named arguments that share a line are flagged", {
  expect_flagged("read_csv(file = path, show_col_types = FALSE)")
  expect_flagged("readr::read_csv(file = path, show_col_types = FALSE)")
  expect_flagged("f(x, a = 1, b = 2)")
  expect_flagged("f(\n  x, y,\n  a = 1,\n  b = 2\n)")
  expect_flagged("df |> summarise(n = n(), mean = mean(x))")
  expect_flagged("f(\"a\" = 1, \"b\" = 2)")
  expect_flagged("f(\n  a = 1, b = 2\n)")
  expect_flagged("f(\n  a = 1,\n  b = 2, c = 3\n)")
})

test_that("arguments named with := count as named", {
  expect_flagged("mutate(df, \"{x}\" := 1, \"{y}\" := 2)")
  expect_flagged("mutate(df, \"{x}\" := 1, z = 2)")
  expect_unflagged("mutate(df, \"{x}\" := 1)")
})

test_that("an argument after a multi-line argument is flagged", {
  expect_flagged("f(a = list(\n  1\n), b = 2)")
})

test_that("one argument per line passes", {
  expect_unflagged("read_csv(\n  file = path,\n  show_col_types = FALSE\n)")
  expect_unflagged("f(a = 1,\n  b = 2)")
  expect_unflagged("f(\n  a = 1, # first\n  b = 2\n)")
  expect_unflagged("f(\n  a = 1\n  , b = 2\n)")
})

test_that("calls with fewer than two named arguments pass", {
  expect_unflagged("log(x)")
  expect_unflagged("mean(x = values)")
  expect_unflagged("head(data, 1)")
  expect_unflagged("c(1, 2, 3)")
  expect_unflagged("mean(x, na.rm = TRUE)")
})

test_that("a trailing comma is not an argument", {
  expect_unflagged("list(\n  a = 1,\n  b = 2,)")
})

test_that("a multi-line block may start on the line of the one before", {
  expect_unflagged("test_that(desc = \"works\", code = {\n  f()\n})")
  expect_unflagged("tryCatch(expr = f(), error = function(e) {\n  NULL\n})")
  expect_unflagged("lapply(X = x, FUN = \\(i) {\n  i\n})")
  expect_unflagged("map(.x = x, .f = ~ {\n  .x\n})")
  expect_unflagged("f(\n  a = x,\n  b = y, {\n  z\n})")
  expect_unflagged("tryCatch(expr = {\n  f()\n}, finally = {\n  g()\n})")
})

test_that("a one-line block or function is an ordinary argument", {
  expect_flagged("tryCatch(expr = f(), error = function(e) NULL)")
  expect_flagged("tryCatch(expr = f(), error = function(e) { NULL })")
})

test_that("definitions and subsets are not calls", {
  expect_unflagged("f <- function(a = 1, b = 2) a")
  expect_unflagged("m[i = 1, drop = FALSE]")
})

test_that("a call gets one lint, at the first shared line", {
  lints <- lintr::lint(
    text = "f(\n  a = 1,\n  b = 2, c = 3, d = 4\n)",
    linters = list(one_argument_per_line_linter())
  )
  expect_length(lints, 1)
  expect_identical(lints[[1]]$line_number, 3L)
})

test_that("nested calls are checked on their own", {
  lints <- lintr::lint(
    text = "f(\n  a = g(x = 1, y = 2),\n  b = h(x = 1, y = 2)\n)",
    linters = list(one_argument_per_line_linter())
  )
  expect_length(lints, 2)
})

test_that("default_linters(nested_calls = TRUE) includes it", {
  linters <- default_linters(nested_calls = TRUE)
  expect_true("one_argument_per_line_linter" %in% names(linters))
  expect_false("one_argument_per_line_linter" %in% names(default_linters()))
})
