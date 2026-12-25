lint_message <- "Set `relationship` in this join"

expect_flagged <- function(code) {
  lintr::expect_lint(
    content = code,
    checks = lint_message,
    linters = join_relationship_linter()
  )
}

expect_unflagged <- function(code) {
  lintr::expect_no_lint(
    content = code,
    linters = join_relationship_linter()
  )
}

test_that("each mutating join without relationship is flagged", {
  expect_flagged("left_join(x, y, by = \"id\")")
  expect_flagged("right_join(x, y, by = \"id\")")
  expect_flagged("inner_join(x, y, by = \"id\")")
  expect_flagged("full_join(x, y, by = \"id\")")
  expect_flagged("left_join(x, y)")
})

test_that("namespaced and piped joins are flagged", {
  expect_flagged("dplyr::left_join(x, y, by = \"id\")")
  expect_flagged("x |> left_join(y, by = \"id\")")
  expect_flagged("x %>% dplyr::inner_join(y, by = \"id\")")
})

test_that("every join in a chain is flagged on its own", {
  lintr::expect_lint(
    content = paste(
      "x |>",
      "  left_join(y, by = \"id\", relationship = \"one-to-one\") |>",
      "  left_join(z, by = \"id\") |>",
      "  full_join(w, by = \"id\")",
      sep = "\n"
    ),
    checks = list(
      list(
        message = lint_message,
        line_number = 3L
      ),
      list(
        message = lint_message,
        line_number = 4L
      )
    ),
    linters = join_relationship_linter()
  )
})

test_that("a relationship set on an inner join does not cover the outer one", {
  lintr::expect_lint(
    content = paste(
      "left_join(",
      "  x,",
      "  inner_join(y, z, relationship = \"one-to-one\")",
      ")",
      sep = "\n"
    ),
    checks = list(
      message = lint_message,
      line_number = 1L
    ),
    linters = join_relationship_linter()
  )
})

test_that("a join that sets relationship is not flagged", {
  expect_unflagged(
    "left_join(x, y, by = \"id\", relationship = \"many-to-one\")"
  )
  expect_unflagged("left_join(x, y, \"relationship\" = \"many-to-one\")")
  expect_unflagged("x |> left_join(y, relationship = expected)")
})

test_that("a join that forwards dots is not flagged", {
  expect_unflagged("function(x, y, ...) left_join(x, y, ...)")
})

test_that("filtering joins and other packages' joins are not flagged", {
  expect_unflagged("semi_join(x, y, by = \"id\")")
  expect_unflagged("anti_join(x, y, by = \"id\")")
  expect_unflagged("nest_join(x, y, by = \"id\")")
  expect_unflagged("other::left_join(x, y, by = \"id\")")
})

test_that("a join function that is only named is not flagged", {
  expect_unflagged("purrr::reduce(tables, left_join)")
})

test_that("a method of the same name is not flagged", {
  expect_unflagged("x$left_join(y)")
  expect_unflagged("self$tables$left_join(y)")
})

test_that("the joins argument sets which functions are checked", {
  lintr::expect_lint(
    content = "full_join(x, y)",
    checks = "Set `relationship`",
    linters = join_relationship_linter(joins = "full_join")
  )
  lintr::expect_no_lint(
    content = "left_join(x, y)",
    linters = join_relationship_linter(joins = "full_join")
  )
})

test_that("default_linters() includes the linter only when asked", {
  linter_name <- "join_relationship_linter"
  on_request <- names(default_linters(nested_calls = TRUE))
  by_default <- names(default_linters())
  expect_in(linter_name, on_request)
  expect_false(linter_name %in% by_default)
})
