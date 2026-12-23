object_name_lints <- function(name) {
  code <- paste(name, "<- 1")
  lintr::lint(
    text = code,
    linters = lms::default_linters()["object_name_linter"]
  )
}

test_that("digits may appear anywhere in a segment", {
  expect_length(object_name_lints("ab507bs_chunk_stem"), 0)
  expect_length(object_name_lints("chunk_ab507bs"), 0)
  expect_length(object_name_lints("x2y"), 0)
  expect_length(object_name_lints("T2D_status"), 0)
  expect_length(object_name_lints("IL6R"), 0)
  # the coding-style chapter recommends this name
  expect_length(object_name_lints("vaccination_coverage_2017_18"), 0)
})

test_that("names accepted before digits were widened still pass", {
  expect_length(object_name_lints("x1"), 0)
  expect_length(object_name_lints("snake_case_ACROs1"), 0)
  expect_length(object_name_lints("prep_IDs_data"), 0)
  expect_length(object_name_lints("IDs_data"), 0)
  expect_length(object_name_lints("IDs2"), 0)
  expect_length(object_name_lints(".hidden_name"), 0)
})

test_that("mixed case and stray underscores still fail", {
  expect_length(object_name_lints("camelCase"), 1)
  expect_length(object_name_lints("camel2Case"), 1)
  expect_length(object_name_lints("PascalCase"), 1)
  expect_length(object_name_lints("x_2Case"), 1)
  expect_length(object_name_lints("a__b"), 1)
  expect_length(object_name_lints("trailing_"), 1)
  expect_length(object_name_lints("dotted.name"), 1)
})
