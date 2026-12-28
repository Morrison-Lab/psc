# The R Code Style page prints chapters/data/style-rules.csv, which says which
# linter checks each rule and whether that linter is on by default. The file is
# outside this package, so the tests skip when lms is tested on its own.
# They use base R functions, because lms depends on neither readr nor stringr.
rules_path <- test_path("../../../chapters/data/style-rules.csv")

read_rules <- function() {
  skip_if_not(file.exists(rules_path), "the psc repository is not here")
  utils::read.csv(rules_path) # nolint: undesirable_function_linter.
}

linter_names <- function(rules, status) {
  linters <- rules$linter[rules$status == status]
  gsub("`", "", linters, fixed = TRUE) # nolint: undesirable_function_linter.
}

test_that("each rule has a known status", {
  rules <- read_rules()
  expect_setequal(rules$status, c("default", "opt-in", "none"))
})

test_that("the linters listed as on by default are on by default", {
  listed <- linter_names(read_rules(), "default")
  expect_in(listed, names(default_linters()))
})

test_that("the linters listed as opt-in are the ones nested_calls turns on", {
  listed <- linter_names(read_rules(), "opt-in")
  turned_on <- setdiff(
    names(default_linters(nested_calls = TRUE)),
    names(default_linters())
  )
  expect_setequal(listed, turned_on)
})

test_that("a rule listed without a linter names none", {
  rules <- read_rules()
  expect_all_equal(rules$linter[rules$status == "none"], "")
})
