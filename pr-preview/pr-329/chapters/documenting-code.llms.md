# Documenting Code

Code

Published

Last modified: 2027-01-01 22:29:10 (PST)

# 1 Function headers

Every function you write must include documentation to describe its purpose, inputs, and outputs. For any reproducible workflows, this is essential, because R is dynamically typed. This means you can pass a `string` into an argument that is meant to be a `data.table`, or a `list` into an argument meant for a `tibble`. It is the responsibility of a function’s author to document what each argument is meant to do and its basic type.

We recommend [`{roxygen2}`](https://roxygen2.r-lib.org/) ([Wickham et al. 2024](#ref-R-roxygen2)) for function documentation. Roxygen2 allows you to describe your functions in special comments next to their definitions, and automatically generates R documentation files (`.Rd` files) and helps manage your package `NAMESPACE`. The roxygen2 format uses `#'` comments placed immediately before the function definition.

Here is an example of documenting a function using roxygen2:

``` r
#' Calculate flu season means by site
#'
#' Make a dataframe with rows for flu season and site
#' containing the number of patients with an outcome, the total patients,
#' and the percent of patients with the outcome.
#'
#' @param data A data frame with variables flu_season, site, studyID, and yname
#' @param yname A string for the outcome name
#' @param silent A boolean specifying whether to suppress console output 
#'   (default: TRUE)
#'
#' @returns A dataframe as described above
#'
#' @examples
#' calc_fluseas_mean(my_data, "hospitalized", silent = FALSE)
#'
calc_fluseas_mean <- function(data, yname, silent = TRUE) {
  ### function code here
  
}
```

The roxygen2 header tells you what the function does, its various inputs, and how you might use it. Also notice that all optional arguments (i.e. ones with pre-specified defaults) follow arguments that require user input.

For more information on roxygen2 syntax and features, see <https://roxygen2.r-lib.org/>.

## 1.1 Using `...` (dots) and `@inheritDotParams`

The `...` argument (pronounced “dots” or “ellipsis”) is a special R construct that allows functions to accept additional arguments that are passed to other functions. This is particularly useful when creating wrapper functions that call other functions internally.

**When to use `...`:**

- You’re creating a wrapper function that calls another function
- You want to allow users to pass additional arguments to an internal function
- You want to provide flexibility without explicitly listing all possible arguments

**Basic example with `...`:**

``` r
#' Plot data with custom ggplot2 styling
#'
#' A wrapper function that creates a scatter plot with custom theme settings.
#' Additional arguments are passed to ggplot2::geom_point().
#'
#' @param data A data frame containing the variables to plot
#' @param x A string specifying the x-axis variable name
#' @param y A string specifying the y-axis variable name
#' @param ... Additional arguments passed to ggplot2::geom_point()
#'
#' @returns A ggplot2 object
#'
#' @examples
#' # Pass color and size arguments to geom_point
#' plot_with_style(my_data, "age", "height", color = "blue", size = 3)
#'
plot_with_style <- function(data, x, y, ...) {
  data |>
    ggplot2::ggplot() +
    ggplot2::aes(
      x = .data[[x]],
      y = .data[[y]]
    ) +
    ggplot2::geom_point(...) +
    ggplot2::theme_minimal()  # Apply a minimal theme
}
```

While the example above documents `...` with a simple description, roxygen2 provides `@inheritDotParams` to automatically inherit parameter documentation from the function you’re calling. This is more robust and maintainable because it automatically stays synchronized with the target function’s documentation.

**Using `@inheritDotParams`:**

``` r
#' Plot data with custom ggplot2 styling
#'
#' A wrapper function that creates a scatter plot with custom theme settings.
#'
#' @param data A data frame containing the variables to plot
#' @param x A string specifying the x-axis variable name
#' @param y A string specifying the y-axis variable name
#' @inheritDotParams ggplot2::geom_point -mapping -data -stat -position
#'
#' @returns A ggplot2 object
#'
#' @examples
#' # Pass color and size arguments to geom_point
#' plot_with_style(my_data, "age", "height", color = "blue", size = 3)
#'
plot_with_style <- function(data, x, y, ...) {
  data |>
    ggplot2::ggplot() +
    ggplot2::aes(
      x = .data[[x]],
      y = .data[[y]]
    ) +
    ggplot2::geom_point(...) +
    ggplot2::theme_minimal()  # Apply a minimal theme
}
```

The `@inheritDotParams` tag:

- Automatically imports parameter documentation from `ggplot2::geom_point()`
- Uses `-mapping -data -stat -position` to exclude parameters that don’t make sense in this context
- Keeps documentation synchronized if the underlying function changes
- Makes it clear which function receives the `...` arguments

**Best practices for `...`:**

1.  **Always document what receives the dots**: Use `@inheritDotParams` when passing to a specific function, or clearly describe where the arguments go

2.  **Exclude irrelevant parameters**: Use the `-param_name` syntax to exclude parameters that don’t apply

3.  **Validate unexpected arguments**: Use [`rlang::check_dots_used()`](https://rlang.r-lib.org/reference/check_dots_used.html) to catch misspelled argument names ([`{rlang}`](https://rlang.r-lib.org/) replaces the older [`{ellipsis}`](https://ellipsis.r-lib.org/) package):

    ``` r
    my_mean <- function(x, ...) {
      rlang::check_dots_used()
      mean(x, ...)
    }

    my_mean(c(1, NA), na.rm = TRUE)
    my_mean(c(1, NA), na.rmm = TRUE) # an error: nothing used `na.rmm`
    ```

    Without the check, the misspelled call returns `NA` and says nothing about the typing error.

4.  **Consider alternatives**: If you’re only passing a few specific arguments, it may be clearer to list them explicitly rather than using `...`

5.  **Name only the arguments your function works with**: Name an argument when your function reads it, changes it, or gives it a different default. Leave an argument in `...` when your function only hands it to the inner function. A named copy has its own default and its own description, and either one can come to disagree with the inner function’s.

6.  **Validate an argument in the function that uses it**: The inner function knows which values it accepts. A second check in the wrapper repeats the rule, and it goes out of date when the inner function changes. Check early in the wrapper only when slow work comes before the inner call, so that a bad value fails before the wait.

For more details on `@inheritDotParams`, see the [roxygen2 documentation on inheriting parameters](https://roxygen2.r-lib.org/articles/rd.html#inheriting-documentation).

## 1.2 Documenting internal helpers: `@keywords internal` over `@noRd`

Document every function you write, including internal helpers that only your other package functions call. The question is *how* the documentation is exposed, not whether it exists.

A helper is kept internal by omitting `@export`, which leaves it out of the `export()` directives in `NAMESPACE` (the function is still in the package namespace, which is why `pkg:::fn` works). Once the function is non-exported, two roxygen tags control how its documentation is generated and indexed, and they behave differently:

| Tag | Generates an `.Rd` file? | Appears in pkgdown reference index? | Accessible via `?pkg:::fn`? |
|----|:--:|:--:|:--:|
| `@noRd` | No | No | No |
| `@keywords internal` | Yes | No | Yes |

Table 1: Comparison of `@noRd` and `@keywords internal` roxygen tags

**Prefer `@keywords internal` for any helper that isn’t part of the package’s public API.**

For more on these tags, see the [roxygen2 documentation](https://roxygen2.r-lib.org/articles/rd.html) and [R Packages (2e): Function documentation](https://r-pkgs.org/man.html). You still get a real `.Rd` file — so future maintainers (or future-you) can run `?pkg:::internal_helper` and see the documentation — but the function stays out of the pkgdown reference and the package’s main help page.

`@noRd` is for cases where you genuinely don’t want documentation to exist at all (e.g., a one-line internal shim where the docstring would be longer than the function). Reach for it sparingly.

**Example:**

``` r
#' Compute the per-row score
#'
#' Internal worker for [public_summary()].
#'
#' @param row A one-row data frame.
#' @returns A numeric scalar.
#'
#' @keywords internal
score_one_row <- function(row) {
  ### function code here
}
```

> **NOTE:**
>
> As someone trying to call a function, it is possible to access a function’s documentation (and internal code) by `CMD-Left-Click`ing the function’s name in RStudio

> **NOTE:**
>
> Depending on how important your function is, the complexity of your function code, and the complexity of different types of data in your project, you can also add “type-checking” to your function with the `assertthat::assert_that()` function. You can, for example, `assert_that(is.data.frame(statistical_input))`, which will ensure that collaborators or reviewers of your project attempting to use your function are using it in the way that it is intended by calling it with (at the minimum) the correct type of arguments. You can extend this to ensure that certain assumptions regarding the inputs are fulfilled as well (i.e. that `time_column`, `location_column`, `value_column`, and `population_column` all exist within the `statistical_input` tibble).

# 2 Script headers

Every file in a project that doesn’t have roxygen function documentation should at least have a header that allows it to be interpreted on its own. It should include the name of the project and a short description for what this file (among the many in your project) does specifically. You may optionally wish to include the inputs and outputs of the script as well, though the next section makes this significantly less necessary.

    ################################################################################
    # @Organization - Example Organization
    # @Project - Example Project
    # @Description - This file is responsible for [...]
    ################################################################################

# 3 Sections and subsections

RStudio ([v1.4 or more recent](https://blog.rstudio.com/2020/12/02/rstudio-v1-4-preview-little-things/)) supports the use of sections and subsections. You can easily navigate through longer scripts using the navigation pane in RStudio. Create sections and subsections with comment lines like these:

    # Section -------

    ## Subsection -------

    ### Sub-subsection -------

# 4 Code folding

Consider using RStudio’s [code folding](https://support.posit.co/hc/en-us/articles/200484568-Code-Folding-and-Sections) feature to collapse and expand different sections of your code. Any comment line with at least four trailing dashes (-), equal signs (=), or pound signs (#) automatically creates a code section. The section headers shown above are examples.

# 5 Comments in the body of your code

Commenting your code is an important part of reproducibility and helps document your code for the future. When things change or break, you’ll be thankful for comments. There’s no need to comment excessively or unnecessarily, but a comment describing what a large or complex chunk of code does is always helpful. See [this file](https://github.com/kmishra9/Flu-Absenteeism/blob/master/Master's%20Thesis%20-%20Spatial%20Epidemiology%20of%20Influenza/1b%20-%20Map-Management.R) for an example of how to comment your code and notice that comments are always in the form of:

    # This is a comment -- first letter is capitalized and spaced away from the pound sign

# 6 Variable labels

## 6.1 Label each key variable when you create it

Add a descriptive label as soon as you create each key variable (any variable that might end up in a figure, table, or output model). The label should explicitly include measurement units where applicable.

In R, prefer the [`{labelled}`](https://larmarange.github.io/labelled/) package over raw base R attributes. `{labelled}` integrates seamlessly with tidyverse pipelines:

``` r
library(labelled)

# Set variable labels directly in a pipeline
data <- data |>
  set_variable_labels(
    blood_lead_level = "Blood lead concentration (ug/dL)",
    pm25_exposure = "Annual average PM2.5 exposure (ug/m^3)"
  )

# Set a single variable label using var_label()
var_label(data$blood_lead_level) <- "Blood lead concentration (ug/dL)"
```

Labeling key variables at the point of creation ensures that downstream table generators (such as [`{gtsummary}`](https://www.danieldsjoberg.com/gtsummary/)) can automatically display human-readable descriptions and correct units without error-prone manual relabeling.

## 6.2 Read labels from the data in plots and tables

Set each label once, on the data, in preprocessing, and let every plot and table read it from there. Don’t type a variable’s label again while building a plot or table: a second copy can drift from the first, and the next plot of the same variable needs a third.

ggplot2 (version 4.0.0 and later) titles each axis and legend with the label of the variable mapped to it, so a plot of labeled data needs no `labs()` call:

``` r
# Preprocessing
wages <- wages |>
  labelled::set_variable_labels(
    age = "Age (years)",
    wage = "Wage (thousands of dollars)"
  )

# Plotting: the axis titles come from the labels
wages |>
  ggplot2::ggplot() +
  ggplot2::aes(
    x = age,
    y = wage
  ) +
  ggplot2::geom_point()
```

Not:

``` r
wages |>
  ggplot2::ggplot() +
  ggplot2::aes(
    x = age,
    y = wage
  ) +
  ggplot2::geom_point() +
  ggplot2::labs(
    x = "Age (years)",
    y = "Wage (thousands of dollars)"
  )
```

A variable that a layer computes, such as the `count` of a histogram, is not a column of the data, so it has no label attribute. Name its label in a vector made in preprocessing, and pass that vector as the plot’s `dictionary`:

``` r
wage_labels <- c(count = "Number of workers")

wages |>
  ggplot2::ggplot() +
  ggplot2::aes(x = wage) +
  ggplot2::geom_histogram() +
  ggplot2::labs(dictionary = wage_labels)
```

A table function that does not read the label attribute takes the labels from the data:

``` r
wage_names <- labelled::var_label(
  wages,
  unlist = TRUE,
  null_action = "fill"
)
knitr::kable(wages, col.names = wage_names)
```

A plot’s `title`, `subtitle`, `caption`, and `alt` text describe the plot, not a variable, so they stay in the plotting code.

`lms::hardcoded_label_linter()` flags a string literal given as a variable’s label in `labs()`, `xlab()`, `ylab()`, a scale’s `name`, a guide’s `title`, a base graphics `xlab` or `ylab`, `knitr::kable(col.names = )`, `DT::datatable(colnames = )`, `gt::cols_label()`, or `flextable::set_header_labels()` (see [`lms`](https://github.com/Morrison-Lab/psc/tree/main/lms)).

*See also [Function Structure and Documentation](../chapters/coding-style.llms.md#sec-function-docs) for function documentation style guidelines.*

# 7 Design Documentation with ADRs

An Architecture Decision Record (ADR) is a short, versioned document that captures a significant design decision: the context that forced the choice, the alternatives considered, the decision itself, and its consequences. Function-level documentation and inline comments explain *code*; an ADR explains a *decision* that shapes many files at once and would otherwise live only in someone’s memory or a long-merged pull request thread.

## 7.1 Decide when to write one

Write an ADR for a non-obvious design choice that affects multiple files or systems: a concurrency or security trade-off, a data layout or dependency choice with long-term consequences, or a naming convention that needs justification. Routine choices that any reader would make the same way do not need one.

## 7.2 Recommended format

Use the four-part template from [Michael Nygard’s “Documenting Architecture Decisions”](https://cognitect.com/blog/2011/11/15/documenting-architecture-decisions):

- **Status**: proposed, accepted, deprecated, or superseded (with a pointer to the successor).
- **Context**: the forces at play — what problem existed and what constraints applied.
- **Decision**: what was chosen, stated in full sentences with an active voice (“We will …”).
- **Consequences**: what becomes easier, what becomes harder, and what future work the decision commits you to.

## 7.3 Store them with the code

Keep ADRs in the repository they describe, as `docs/adr-<topic>.md` files (or a `docs/decisions/` directory once there are more than a few), so they are versioned, reviewable, and greppable alongside the code.

## 7.4 Reference them from code

Point to the ADR with a terse inline comment — `# see docs/adr-<topic>.md, "<section>" section` — instead of duplicating the rationale in comments. This keeps scripts readable while making the full reasoning one hop away, and it means the rationale has one home to update when the decision changes.

## 7.5 Relationship to pull request descriptions

A PR description explains *why this change, now*, and effectively disappears from view once the PR merges; an ADR persists in the repository and keeps answering “why is it built this way?” long after the merge. When a PR implements a significant decision, write the ADR in that PR and let the PR description summarize and link to it.

Back to top

## References

Wickham, Hadley, Peter Danenberg, Gábor Csárdi, and Manuel Eugster. 2024. *Roxygen2: In-Line Documentation for r*. <https://roxygen2.r-lib.org/>.
