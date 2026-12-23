test_that("group_by() feeding one verb before ungroup() is flagged", {
  lintr::expect_lint(
    "df |> group_by(g) |> summarise(m = mean(x)) |> ungroup()",
    list(
      message = "summarise\\(\\) with its `\\.by` argument",
      column_number = 7L
    ),
    per_operation_grouping_linter()
  )
  lintr::expect_lint(
    paste(
      "df |> dplyr::group_by(g) |> dplyr::mutate(y = x - mean(x)) |>",
      "dplyr::ungroup()"
    ),
    "mutate\\(\\) with its `\\.by` argument",
    per_operation_grouping_linter()
  )
  lintr::expect_lint(
    "df |> group_by(g) |> filter(x > 0) |> ungroup() |> arrange(x)",
    "filter\\(\\) with its `\\.by` argument",
    per_operation_grouping_linter()
  )
})

test_that("the magrittr pipe and data as group_by()'s argument match too", {
  lintr::expect_lint(
    "df %>% group_by(g) %>% reframe(q = quantile(x)) %>% ungroup()",
    "reframe\\(\\) with its `\\.by` argument",
    per_operation_grouping_linter()
  )
  lintr::expect_lint(
    "group_by(df, g) |> summarize(n = n()) |> ungroup()",
    list(
      message = "summarize",
      line_number = 1L,
      column_number = 1L
    ),
    per_operation_grouping_linter()
  )
})

test_that("selection helpers, strings and ungroup(.) still match", {
  lintr::expect_lint(
    "df %>% group_by(across(all_of(v)), \"h\") %>% mutate(y = 1) %>% ungroup(.)", # nolint: line_length_linter.
    "mutate",
    per_operation_grouping_linter()
  )
  lintr::expect_lint(
    "group_by(read(f), g) |> summarise(n = n()) |> ungroup()",
    "summarise",
    per_operation_grouping_linter()
  )
})

test_that("a multi-line chain with comments is flagged at group_by()", {
  code <- paste(
    "out <- df |>",
    "  # group for one summary",
    "  group_by(g) |>",
    "  summarise(m = mean(x)) |>",
    "  ungroup()",
    sep = "\n"
  )
  lintr::expect_lint(
    code,
    list(
      message = "summarise",
      line_number = 3L
    ),
    per_operation_grouping_linter()
  )
})

test_that("slice_*() verbs are told to use `by`, without the dot", {
  lintr::expect_lint(
    "df |> group_by(g) |> slice_max(x, n = 1) |> ungroup()",
    "slice_max\\(\\) with its `by` argument",
    per_operation_grouping_linter()
  )
  lintr::expect_lint(
    "df |> group_by(g) |> slice(1) |> ungroup()",
    "slice\\(\\) with its `\\.by` argument",
    per_operation_grouping_linter()
  )
})

test_that("group_modify() is pointed to reframe()", {
  code <- paste(
    "df |>",
    "  group_by(across(all_of(draw_vars))) |>",
    "  group_modify(~ draw(.x)) |>",
    "  ungroup()",
    sep = "\n"
  )
  lintr::expect_lint(
    code,
    "Use reframe\\(\\.by = \\.\\.\\., f\\(pick\\(everything\\(\\)\\)\\)\\)",
    per_operation_grouping_linter()
  )
})

test_that("per-operation grouping and persistent grouping are not flagged", {
  linter <- per_operation_grouping_linter()
  lintr::expect_no_lint("df |> summarise(m = mean(x), .by = g)", linter)
  # Grouping feeds two verbs.
  lintr::expect_no_lint(
    "df |> group_by(g) |> filter(x > 0) |> summarise(m = mean(x)) |> ungroup()",
    linter
  )
  # No ungroup(): the grouping may be meant to persist.
  lintr::expect_no_lint("df |> group_by(g) |> mutate(y = x - mean(x))", linter)
  # ungroup() given columns keeps some grouping.
  lintr::expect_no_lint(
    "df |> group_by(g, h) |> mutate(y = 1) |> ungroup(h)",
    linter
  )
  # .add and .drop have no .by equivalent.
  lintr::expect_no_lint(
    "df |> group_by(g, .add = TRUE) |> mutate(y = 1) |> ungroup()",
    linter
  )
  lintr::expect_no_lint(
    "df |> group_by(g, .drop = FALSE) |> summarise(n = n()) |> ungroup()",
    linter
  )
  # A computed or named grouping has no tidy-select `.by` form.
  lintr::expect_no_lint(
    "df |> group_by(decade = year %/% 10) |> summarise(n = n()) |> ungroup()",
    linter
  )
  lintr::expect_no_lint(
    "df |> group_by(year %/% 10) |> summarise(n = n()) |> ungroup()",
    linter
  )
  lintr::expect_no_lint(
    "group_by(read(f), toupper(g)) |> summarise(n = n()) |> ungroup()",
    linter
  )
  # cur_group_id() would number the groups differently under `.by`.
  lintr::expect_no_lint(
    "df |> group_by(g) |> mutate(id = cur_group_id()) |> ungroup()",
    linter
  )
  # group_modify() with `.keep` or the `.y` key has no reframe() form.
  lintr::expect_no_lint(
    "df |> group_by(g) |> group_modify(f, .keep = TRUE) |> ungroup()",
    linter
  )
  lintr::expect_no_lint(
    "df |> group_by(g) |> group_modify(~ f(.x, .y)) |> ungroup()",
    linter
  )
  # A verb with no per-operation grouping argument.
  lintr::expect_no_lint(
    "df |> group_by(g) |> arrange(x, .by_group = TRUE) |> ungroup()",
    linter
  )
})

test_that("default_linters() adds it only with the readability linters", {
  off <- names(default_linters())
  on <- names(default_linters(nested_calls = TRUE))
  expect_false("per_operation_grouping_linter" %in% off)
  expect_true("per_operation_grouping_linter" %in% on)
})
