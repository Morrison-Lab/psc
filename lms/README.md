# lms --- Lab Manual Style

`lms` ("lab manual style") is a shared
[`{lintr}`](https://lintr.r-lib.org/) configuration.
It is packaged as a small R package
so every repository that uses it enforces the **same** linter set
without copy-pasting `.lintr.R` files,
which drift apart over time.

It lives in the `lms/` subdirectory of
[`Morrison-Lab/psc`](https://github.com/Morrison-Lab/psc),
the repository behind
[Principles of Scientific Computing](https://morrison-lab.github.io/psc/).
It was written for, and first kept in, the
[UCD-SERG lab manual](https://github.com/UCD-SERG/lab-manual),
and moved here with its history in October 2026.
It exports:

- `default_linters()` --- the canonical linter set:
  `lintr::linters_with_defaults()` plus the lab's rules.
  Those rules are `|>` pipe consistency,
  snake_case object names, with uppercase acronyms and digits allowed
  (plus backticked math notation names such as `` `Pr(y)` ``),
  `cli::`-oriented undesirable functions,
  the tidyverse replacements for `data.frame()`, `read.csv()`, `rbind()`, `cbind()`, `gsub()`,
  and the other function-name swaps in the coding-style chapter's list
  (not `as.Date(NA)` or `attr(x, "label") <-`, which are not function names),
  function-location and function-length checks,
  and condition-class assertions for `testthat` expectations that match `regexp`.
- `nested_call_linter()` and `bare_condition_linter()` --- the no-nested-calls policy.
  The first flags a call passed straight to another call (name it, or pipe).
  Inside a data-masking or quoting call (`mutate()`, `filter()`, `reframe()`, `quote()`, `with()`, `subset()`, and so on),
  and for tidyselect helpers, `aes()` and `vars()`, it flags nothing.
  The second flags an `if()` or `while()` condition that is not already a bare name or `TRUE`/`FALSE`,
  as in `while (TRUE)`.
  `ggplot_args_linter()` is the third: it flags any argument of `ggplot()` (`aes()` or the data),
  so pipe the data into a bare `ggplot()` and add the mapping as its own layer (`df |> ggplot() + aes(x = x, y = y)`).
  `aes_args_named_linter()` is a fourth, a readability check:
  it flags every unnamed argument of `aes()`, so write `aes(x = day, y = Volume)`.
  `base_subset_linter()` is a fifth: it flags a `[` call with an empty index (`df[i, ]`, `df[, j]`),
  so subset a data frame with `dplyr::filter()`, `dplyr::select()` and `dplyr::pull()`, and mark a matrix `# nolint`.
  `hardcoded_label_linter()` is a sixth: it flags a string literal given as a variable's label
  in `labs()`, `xlab()`, `ylab()`, a scale's `name`, a guide's `title`,
  a base graphics `xlab` or `ylab`,
  or a table's column labels (`kable(col.names = )`, `gt::cols_label()` and the like),
  so set labels on the data in preprocessing (`labelled::set_variable_labels()`) and let the plot or table read them.
  `per_operation_grouping_linter()` is a seventh: it flags a `group_by()` whose grouping feeds one verb before a bare `ungroup()`,
  as in `df |> group_by(g) |> summarise(m = mean(x)) |> ungroup()`,
  so group that one verb with its `.by` argument (`by` for `slice_head()` and the other `slice_*()` verbs),
  or replace `group_modify()` with `reframe(.by = ..., f(pick(everything())))`.
  `one_argument_per_line_linter()` is an eighth: it flags a call with two or more named arguments
  when two of its arguments share a line, as in `read_csv(file = path, show_col_types = FALSE)`,
  except that a multi-line `{` block, or a function or formula whose body is one,
  may start on the line of the argument before it.
  `join_relationship_linter()` is a ninth: it flags a dplyr mutating join (`left_join()`, `right_join()`, `inner_join()`, or `full_join()`)
  that does not set `relationship`,
  so say how many rows you expect to match, as in `relationship = "many-to-one"`.
  All nine are off by default while existing code is swept;
  turn them on with `lms::default_linters(nested_calls = TRUE)`.
- `undesirable_functions()` --- the underlying undesirable-function map,
  if a repo needs to extend it.

## Using lms in a repository

Each applied repo keeps a thin `.lintr.R`
that calls `lms::default_linters()`
and supplies its **own** local exclusions:

```r
# .lintr.R
if (!requireNamespace("lms", quietly = TRUE)) {
  stop(  # nolint: undesirable_function_linter. .lintr.R is config, not package code.
    "Package 'lms' is required to lint this project. Install it with:\n",
    "  install.packages('remotes')\n",
    "  remotes::install_github(\n",
    "    'Morrison-Lab/psc/lms@lms-v0.5.0'\n",
    "  )",
    call. = FALSE
  )
}
linters <- lms::default_linters()

# Exclusions are repo-specific and stay LOCAL --- do not move them into lms.
exclusions <- list(
  `data-raw` = list(pipe_consistency_linter = Inf)
)
```

Install `lms` in CI with an **explicit** step in the lint workflow,
before linting:

```yaml
- name: Install lms (shared linter config)
  run: |
    install.packages("remotes")
    remotes::install_github(
      "Morrison-Lab/psc/lms@lms-v0.5.0"
    )
  shell: Rscript {0}
```

For local linting, install `lms` once the same way.

Pin a release tag, as here, or the full commit SHA behind it.
[`NEWS.md`](NEWS.md) says what each version adds.

## Do NOT declare lms in DESCRIPTION

`lms` is **lint-only tooling, not a runtime dependency**:
it is a linter configuration, not something your package calls.
Keep it out of `Imports` and `Suggests`,
and do not add a `Remotes:` entry for it.
There are two reasons:

1. **`{pak}` cannot resolve the subdir Remote.**
   A reference to a package in a repo *subdirectory*,
   such as `Morrison-Lab/psc/lms@<ref>`,
   resolves with the `{remotes}` package
   but **not** with `{pak}` or `r-lib/actions/setup-r-dependencies`,
   which fail with `Can't find package called lms`.
   If `lms` is in `Suggests`,
   that failure breaks *every* `{pak}`-based workflow in the consuming repo
   (for example, a bibliography/DOI check),
   even ones unrelated to linting.
2. **CRAN hygiene.**
   `.lintr.R` is a dev-time config file, not test code,
   so `R CMD check` never executes it.
   There is no CRAN footprint,
   and a linter config has no place in a package's declared dependency graph.

The version pin lives in the CI configuration, not in DESCRIPTION:
in an `install_github(...@<ref>)` step,
or in a setting such as `lms-ref`, as [`consumers.csv`](consumers.csv) shows.

## Versioning

`lms` releases are git **tags** on psc `main`,
named `lms-v` plus the `Version:` in `lms/DESCRIPTION`
(for example, `lms-v0.4.0`).
The `lms-` prefix keeps these tags apart from anything else the repository tags.

After a release, the first rule change sets `Version:` in `lms/DESCRIPTION`
to the released number plus `.9000` (for example, `0.4.0.9000`)
and starts a "development version" section at the top of `lms/NEWS.md`.
Later changes add to that section.
Say whether the change is on by default,
because that decides whether other repositories see new findings.
Update the rule's row in `chapters/data/style-rules.csv` in the same pull request.

To release the changes collected there:

1. In a pull request, set `Version:` in `lms/DESCRIPTION` to the release number,
   and rename the "development version" heading in `lms/NEWS.md` to match.
2. In the same pull request, update the tag in this README's install examples.
3. After it merges, tag the merge commit on `main` and push the tag.
4. Open a pull request in each consuming repository that moves its pin to the new tag.
   [`consumers.csv`](consumers.csv) lists the public repositories,
   and `lds`, which is private but whose notes are public.
   Each row names the file that holds the pin and the setting to change.
5. Search for consumers the list lacks, private repositories included.
   Skip the hits in `psc` itself.
   Move the pins of the others too.
   Add each public one to `consumers.csv`:

   ```bash
   gh api -X GET search/code -f q='"lms-ref" org:Morrison-Lab' \
     --jq '.items[] | .repository.name + " " + .path'
   gh api -X GET search/code -f q='"psc/lms@" org:Morrison-Lab' \
     --jq '.items[] | .repository.name + " " + .path'
   ```

The pins themselves are not in the list,
because they change with each bump.
Read the current one in the file.

Pinning to a tag or commit (not `main`)
means routine edits to the guide never churn downstream linting.

Releases before the move are tags on the lab manual
(`remotes::install_github("UCD-SERG/lab-manual/lms@v0.1.0")`),
and they still install from there.

## Developing lms

Because `default_linters()` includes `object_usage_linter()`,
lint **this** package with the source loaded
so symbols (and `.onLoad()` side effects) resolve correctly.
From the `lms/` directory, run:

```r
pkgload::load_all()
lintr::lint_package()
```

`lms/.lintr.R` sets the linters (`default_linters()`) and exclusions.
It has to be there:
lintr looks for a config in parent directories too,
so without it, linting `lms/` inside psc would read psc's root `.lintr.R`,
which excludes `lms/` and so reports no lints at all.
psc's `lint-lms` CI job runs the same two calls from the repository root,
passing `"lms"` as the path to each.

`.onLoad()` calls `rex::register_shortcuts()`
so the `{rex}` DSL tokens used in the snake_case regex
are not flagged as undefined globals.
After editing `R/` roxygen comments, run `devtools::document()`.
