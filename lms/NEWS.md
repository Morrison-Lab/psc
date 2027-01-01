# lms (development version)

- The messages of `function_length_linter()` and `function_location_linter()`
  link to the pages that now hold their rules, after the Coding Practices page was split
  ([#299](https://github.com/Morrison-Lab/psc/issues/299)).

# lms 0.5.0

No default linter changed, so code that passed with 0.4.0 still passes.

## Linters that are off by default

These run only with `default_linters(nested_calls = TRUE)`.
A repository that uses that option may see new findings.

- New `one_argument_per_line_linter()` flags a call with two or more named arguments
  when two of its arguments share a line,
  except that a multi-line `{` block, or a function or formula whose body is one,
  may start on the line of the argument before it
  ([#197](https://github.com/Morrison-Lab/psc/issues/197)).
- New `join_relationship_linter()` flags a `left_join()`, `right_join()`, `inner_join()`, or `full_join()`
  that does not set `relationship`
  ([#202](https://github.com/Morrison-Lab/psc/issues/202)).

# lms 0.4.0

This is the first release tagged in this repository.
Install it with `remotes::install_github("Morrison-Lab/psc/lms@lms-v0.4.0")`.

## Linters that are on by default

- `object_name_linter()` now accepts digits anywhere in a name segment,
  so study codes, lab markers, and years pass:
  `ab507bs_chunk_stem`, `T2D_status`, `vaccination_coverage_2017_18`
  ([#222](https://github.com/Morrison-Lab/psc/issues/222)).
- `object_name_linter()` now accepts a backticked math notation name,
  such as `` `Pr(y)` `` or `` `Pr(x1 | y)` ``
  ([#209](https://github.com/Morrison-Lab/psc/pull/209)).

No linter was added to this set, so code that passed with 0.3.0 still passes.

## Linters that are off by default

These run only with `default_linters(nested_calls = TRUE)`.
A repository that uses that option may see new findings.

- New `base_subset_linter()` flags a `[` call with an empty index, such as `df[i, ]`
  ([#111](https://github.com/Morrison-Lab/psc/pull/111)).
- New `hardcoded_label_linter()` flags a variable label written in plot or table code
  ([#190](https://github.com/Morrison-Lab/psc/pull/190)).
- New `per_operation_grouping_linter()` flags a `group_by()` that feeds one verb before `ungroup()`
  ([#213](https://github.com/Morrison-Lab/psc/pull/213)).
- `nested_call_linter()` no longer flags calls inside `reframe()`
  and the other dplyr functions that take data-masking arguments
  ([#213](https://github.com/Morrison-Lab/psc/pull/213)).

## Package details

- The title, description, and maintainer now match the package's home in
  [Principles of Scientific Computing](https://morrison-lab.github.io/psc/).

# lms 0.3.0

- New `aes_args_named_linter()`, off by default, flags every unnamed argument of `aes()`
  ([#96](https://github.com/Morrison-Lab/psc/pull/96)).

# lms 0.2.1

- `undesirable_functions()`, which is on by default, now lists the base R functions
  that the coding-style chapter replaces with tidyverse ones,
  such as `data.frame()`, `read.csv()`, and `gsub()`
  ([#55](https://github.com/Morrison-Lab/psc/pull/55)).
- New `ggplot_args_linter()`, off by default, flags any argument of `ggplot()`
  ([#89](https://github.com/Morrison-Lab/psc/pull/89)).

# lms 0.2.0

- `default_linters()` gains the `nested_calls` argument, which is `FALSE` by default.
- New `nested_call_linter()` flags a call passed straight to another call
  ([#54](https://github.com/Morrison-Lab/psc/pull/54)).
- New `bare_condition_linter()` flags an `if()` or `while()` condition that is not a bare name,
  `TRUE`, or `FALSE`
  ([#56](https://github.com/Morrison-Lab/psc/pull/56)).

# lms 0.1.2

- `condition_class_linter()` now matches the arguments of an expectation the way R does,
  so a positional, partially named, or piped `class` counts
  ([#40](https://github.com/Morrison-Lab/psc/pull/40)).

# lms 0.1.1

- The package moved here from the
  [UCD-SERG lab manual](https://github.com/UCD-SERG/lab-manual), with its history
  ([#33](https://github.com/Morrison-Lab/psc/pull/33)).
