# R Coding Practices

Code

Published

Last modified: 2026-12-30 15:13:59 (PST)

## 1 Protocols for Code and Data

Just as wet labs have strict safety protocols to ensure reproducible results and prevent contamination, computational work needs protocols for coding and data management. These protocols are not suggestions—they are essential practices that:

- **Ensure reproducibility**: Others (including your future self) can recreate your analysis
- **Prevent errors**: Systematic approaches reduce the risk of mistakes
- **Enable collaboration**: Consistent practices allow team members to work together efficiently
- **Maintain data integrity**: Proper handling prevents data corruption and loss
- **Support publication**: Well-documented, reproducible code is increasingly required for publication

**Violating these protocols can have serious consequences**, including invalid results, wasted time, inability to publish, and damage to scientific credibility. Treat coding and data management protocols with the same seriousness as you would safety protocols in a wet lab.

## 2 The Tool-Building Mindset

A tool is anything that makes a task easier when that task would otherwise be repetitive, hard, or impossible — a script, a function, a package, a spreadsheet, a checklist, or a CI workflow. Aaron Crosman’s [Tool Building Mindset](https://spinningcode.org/2024/05/tool-building/) argues for taking that expansive view deliberately: everyone who works with technology should, can, and already does build tools for themselves, whether or not they think of themselves as a “developer.”

The mindset in practice:

- **Notice the friction.** When you catch yourself repeating a task, following a fragile manual sequence, or avoiding something because it is tedious, treat that as a signal to build (or find) a tool for it.
- **Look before you build — then chip away.** Check whether an existing tool already solves the problem (see [Prefer Existing Packaged Functions](../chapters/coding-style.llms.md#sec-prefer-packaged-functions)); when nothing quite fits, don’t let “not worth the effort” stop you: a tool that removes part of an annoying task is already good enough to start with.
- **Start small and grow the tool as it earns it.** A copy-pasted snippet becomes a function; a function used across analyses becomes a package (see [Section 4](#sec-r-workflow)); a workflow copied between repositories becomes a shared, reusable one.
- **Build for your own repeated use first.** A tool that saves you an hour a week justifies itself quickly, and the discipline of packaging it (documentation, tests) makes it usable by the next person too.
- **Don’t gold-plate.** The tool only needs to beat doing the task by hand; polish it further only when its use grows to warrant it.

Much shared research infrastructure comes from exactly this pattern: the Morrison Lab’s [`{snapr}`](https://morrison-lab.github.io/snapr/) package packages snapshot-testing helpers, the [`{lms}`](https://github.com/Morrison-Lab/psc/tree/main/lms) linter package, written for the UCD-SERG lab manual and now kept in this guide’s repository, packages a shared lint configuration, and the [Morrison-Lab/gha](https://github.com/Morrison-Lab/gha) repository collects reusable CI workflows and composite actions shared across the Morrison Lab’s repositories.

## 3 Essential R Package Development Tools

The following tools are essential for R package development:

### 3.1 usethis: Package Setup and Management

`usethis` automates common package development tasks:

``` r
# Install usethis
install.packages("usethis")

# Create a new package
usethis::create_package("~/myproject")

# Add common components
usethis::use_mit_license()          # Add a license
usethis::use_git()                  # Initialize git
usethis::use_github()               # Connect to GitHub
usethis::use_testthat()             # Set up testing infrastructure
usethis::use_vignette("intro")      # Create a vignette (shipped with package)
usethis::use_article("case-study")  # Create an article (website-only)
usethis::use_data_raw("dataset")    # Create data processing script
usethis::use_package("dplyr")       # Add a dependency
usethis::use_pipe()                 # No longer recommended: magrittr pipe

# Increment version (for a release, or where pull requests raise it)
usethis::use_version()              # Increment package version
```

### 3.2 devtools: Development Workflow

`devtools` provides the core development workflow:

``` r
# Install devtools
install.packages("devtools")

# Load your package for interactive development
devtools::load_all()                # Like library(), but for development

# Documentation
devtools::document()                # Generate documentation from roxygen2

# Testing
devtools::test()                    # Run all tests
devtools::test_active_file()        # Run tests in current file

# Checking
devtools::check()                   # R CMD check (comprehensive validation)
devtools::check_man()               # Check documentation only

# Dependencies
devtools::install_dev_deps()        # Install all development dependencies

# Building
devtools::build()                   # Build package bundle
devtools::install()                 # Install package locally
```

> **TIP:**
>
> Running `R CMD check` workflows on GitHub Actions introduces runner startup overhead and delay, as virtual environments must be provisioned and system-level dependencies configured on each run. Always run `devtools::check()` locally before pushing to GitHub to catch errors, warnings, and NOTEs early while conserving CI resources.

#### Check your setup at the start of a work session

Problems that look like bugs in your code can come from an outdated tool. Two functions report on your setup:

- `devtools::dev_sitrep()` tells you whether R, RStudio, devtools, and the packages that your package depends on are up to date. On Windows, it also tells you whether the build tools (Rtools) are installed.
- `usethis::git_sitrep()` checks your Git user name and email, your GitHub access, and the remote repositories of the current project.

Run them when you start work after a break, or when something fails for no clear reason. In a project that uses [`{renv}`](https://rstudio.github.io/renv/), don’t update packages because of this report alone, since the project records the versions it needs.

#### Install a development version

A bug in a CRAN package may already be fixed in its development version. To install that version, use `install_dev()` from [`{remotes}`](https://remotes.r-lib.org/), which finds the package’s repository from its CRAN page:

``` r
remotes::install_dev("dplyr")
```

A development version can change or break at any time. Once the CRAN version has the fix, go back to it with `install.packages("dplyr")`. In a project that uses `{renv}`, the next `renv::snapshot()` records whichever version is installed, so tell your collaborators if you leave a development version there.

### 3.3 pkgdown: Package Websites

`pkgdown` builds beautiful documentation websites from your package:

``` r
# Install pkgdown
install.packages("pkgdown")

# Set up pkgdown
usethis::use_pkgdown()

# Build website locally
pkgdown::build_site()

# Preview in browser
pkgdown::build_site(preview = TRUE)

# Build components separately
pkgdown::build_reference()          # Function reference
pkgdown::build_articles()           # Vignettes
pkgdown::build_home()               # Home page from README
```

**Configure your pkgdown site** with `_pkgdown.yml`:

``` yaml
url: https://YOUR-ORG.github.io/YOURPROJECT

template:
  bootstrap: 5

reference:
  - title: "Data Preparation"
    desc: "Functions for preparing and cleaning data"
    contents:
    - prep_study_data
    - validate_data
  
  - title: "Analysis"
    desc: "Core analysis functions"
    contents:
    - run_primary_analysis
    - sensitivity_analysis

articles:
  - title: "Analysis Workflow"
    navbar: Analysis
    contents:
    - 01-data-preparation
    - 02-primary-analysis
    - 03-sensitivity-analysis
```

### 3.4 Alternatives to pkgdown

While [`{pkgdown}`](https://pkgdown.r-lib.org/) is the standard tool for creating package documentation websites, several alternatives exist that may better suit specific needs, particularly for generating multiple output formats beyond HTML.

#### altdoc

[`{altdoc}`](https://altdoc.etiennebacher.com/) is a flexible alternative that supports multiple documentation frameworks, including Quarto, Docsify, MkDocs, and Docute. It is especially useful when you need to generate documentation in multiple formats.

**Key features:**

- Supports multiple documentation frameworks (Quarto, Docsify, MkDocs, Docute)
- Renders Quarto and R Markdown vignettes to HTML websites
- When using Quarto as the framework, vignettes can be authored to support multiple output formats (HTML, PDF, DOCX, reveal.js presentations), and Quarto can include download links for alternative formats on the HTML site ([see Quarto documentation on multiple formats](https://quarto.org/docs/output-formats/html-multi-format.html))
- Handles function reference pages, README, NEWS, and other standard documentation
- Easy preview and deployment workflow

**Basic usage:**

``` r
# Install altdoc
install.packages("altdoc")

# Set up documentation with Quarto
altdoc::setup_docs(tool = "quarto_website")

# Or use other frameworks
# altdoc::setup_docs(tool = "docsify")
# altdoc::setup_docs(tool = "mkdocs")
# altdoc::setup_docs(tool = "docute")

# Render documentation
altdoc::render_docs()

# Preview in browser
altdoc::preview_docs()
```

**When to choose altdoc:**

- You want to use Quarto’s modern publishing system for your documentation website
- You need vignettes that can be downloaded in multiple formats (when authored with Quarto’s multi-format support)
- You prefer a different documentation framework than pkgdown’s Bootstrap-based approach (Docsify, MkDocs, or Docute)
- You need more flexibility in site design and structure

**Publishing with GitHub Actions:**

`altdoc::setup_github_actions()` adds a workflow, `.github/workflows/altdoc.yaml`, that builds the site and pushes it to the `gh-pages` branch. [That default workflow](https://github.com/etiennebacher/altdoc/blob/main/inst/gha/altdoc.yaml) is enough for a package with one version of its documentation. As of December 2026, it has three limits:

- It builds the site on pull requests, but does not publish a preview of them.
- It deploys to the root of the site, so after any push to `main`, readers see the development version and not the one they installed.
- It deploys with `clean: false`, so pages that you delete stay on the site.

For a Quarto website, publish pull request previews and keep development and release documentation side by side with the reusable [`altdoc-multiversion-docs.yml`](https://github.com/Morrison-Lab/gha/blob/main/.github/workflows/altdoc-multiversion-docs.yml) workflow from [`Morrison-Lab/gha`](https://github.com/Morrison-Lab/gha). Replace `altdoc.yaml` with its [example caller](https://github.com/Morrison-Lab/gha/blob/main/examples/altdoc-multiversion-docs.yml), because two workflows that deploy to `gh-pages` would overwrite each other. The workflow edits `altdoc/quarto_website.yml`, so that file needs a `repo-url`, and a GitHub icon and a “Versions” menu in its navbar.

#### pkgsite

[`{pkgsite}`](https://github.com/pachadotdev/pkgsite) provides a minimal, lightweight alternative to pkgdown, focusing on simplicity and ease of customization.

**Key features:**

- Minimal CSS framework (no Bootstrap)
- Simple, clean design that is easy to customize
- Similar `build_site()` function to pkgdown
- Lightweight and fast
- Can be published via GitHub Pages or other static site hosts

**Basic usage:**

``` r
# Install pkgsite (not on CRAN as of early 2026)
pak::pkg_install("pachadotdev/pkgsite")

# Build and preview site
pkgsite::build_site(preview = TRUE)

# Build with custom URL and lazy rebuilding
pkgsite::build_site(
  # Replace with your real docs domain.
  url = "https://example.com",
  lazy = TRUE,
  preview = TRUE
)
```

**When to choose pkgsite:**

- You want a minimal, lightweight documentation site
- You prefer to customize CSS styling from scratch
- You don’t need the extensive features of pkgdown
- You want faster build times for simple packages

#### Quarto for Package Documentation

While not a dedicated package documentation tool, Quarto can be used to create sophisticated documentation websites for R packages, particularly when combined with custom scripts or tools like [`{ecodown}`](https://github.com/edgararuiz/ecodown) (experimental and intended for internal use).

**Discussion and resources:**

- [Quarto discussion on pkgdown alternative](https://github.com/orgs/quarto-dev/discussions/1591)
- pkgdown itself now supports Quarto vignettes (as of version 2.1.0)

**When to consider Quarto:**

- You want complete control over site structure and design
- You’re already using Quarto for other documentation
- You need advanced publishing features beyond what pkgdown offers
- You’re comfortable writing custom scripts for function reference extraction

#### Comparison Summary

| Tool | Complexity | Website Output | Multi-format Support | Customization | Best For |
|----|----|----|----|----|----|
| pkgdown | Standard | HTML | Limited (via Quarto vignettes) | Template-based | Most R packages, standard documentation needs |
| altdoc | Moderate | HTML | Yes (via Quarto-authored vignettes with download links) | Framework-dependent | Quarto-based workflows, flexible frameworks |
| pkgsite | Minimal | HTML | No | High (simple CSS) | Lightweight sites, custom styling |
| Quarto | Advanced | HTML (for websites) | Yes (native - can output to PDF, DOCX, reveal.js, EPUB) | Complete | Full control, advanced features |

**Recommendation:** Use pkgdown for most standard R package documentation needs. Consider altdoc when you prefer Quarto’s publishing system or want flexibility to choose between documentation frameworks (Quarto, Docsify, MkDocs, Docute). If you choose altdoc with Quarto, you can author vignettes to provide downloadable PDF and DOCX versions alongside the HTML website. Choose pkgsite for minimalist websites with easy CSS customization. Use Quarto directly only if you need complete control and are comfortable with more complex setup.

## 4 Complete Package Development Workflow

Here’s a typical workflow for developing an R package:

### 4.1 1. Initial Setup

**Starting from a template (recommended):**

Using an R package template such as [`Morrison-Lab/rpt`](https://github.com/Morrison-Lab/rpt) is the fastest way to get started with a new R package, as it provides pre-configured settings, GitHub Actions workflows, and development tools:

- **R Package Template (`rpt`)** - Our recommended template with pre-configured development tools and CI workflows:
  - Repository: <https://github.com/Morrison-Lab/rpt>
  - Click “Use this template” → “Create a new repository” on GitHub
  - Clone your new repository and start developing

The template includes pre-configured:

- GitHub Actions workflows for R CMD check, test coverage, and pkgdown deployment
- Development tools setup ([`{usethis}`](https://usethis.r-lib.org/), [`{devtools}`](https://devtools.r-lib.org/), [`{roxygen2}`](https://roxygen2.r-lib.org/))
- Testing infrastructure ([`{testthat}`](https://testthat.r-lib.org/))
- Code styling and linting configurations
- Package documentation structure

While the template jumpstarts your project with up-to-date configuration and workflow files, you should still come up to speed on what all the config files do so you can modify and debug them as needed. The template serves as a central location for the most current versions of these files and best practices.

**Starting from scratch:**

If you prefer to start from scratch or need to understand each setup step, you can create a new package manually:

``` r
# Create package structure
usethis::create_package("~/myproject")

# Set up infrastructure
usethis::use_git()
usethis::use_github()
usethis::use_testthat()
usethis::use_pkgdown()
usethis::use_mit_license()
usethis::use_readme_rmd()
```

### 4.2 2. Add Dependencies

``` r
# Add packages your project depends on
usethis::use_package("dplyr")
usethis::use_package("ggplot2")
usethis::use_package("readr")

# Add packages only needed for development/testing
usethis::use_package("testthat", type = "Suggests")
```

### 4.3 3. Write Functions

Create functions in `R/` directory with roxygen2 documentation:

``` r
#' Prepare Study Data
#'
#' Clean and prepare raw study data for analysis.
#'
#' @param raw_data A data frame containing raw study data
#' @param validate Logical; whether to run validation checks
#'
#' @returns A cleaned data frame ready for analysis
#'
#' @examples
#' raw_data <- read_csv("data.csv")
#' clean_data <- prep_study_data(raw_data)
#'
#' @export
prep_study_data <- function(raw_data, validate = TRUE) {
  # Function implementation
}
```

### 4.4 4. Document

``` r
# Generate documentation from roxygen2 comments
devtools::document()
```

### 4.5 5. Test

Create tests in `tests/testthat/`:

``` r
# tests/testthat/test-data_prep.R
test_that("prep_study_data handles missing values", {
  raw_data <- data.frame(x = c(1, NA, 3))
  result <- prep_study_data(raw_data)
  expect_false(anyNA(result$x))
})
```

Run tests:

``` r
devtools::test()
```

### 4.6 6. Check

``` r
# Comprehensive package check
devtools::check()
```

Fix any warnings or errors before proceeding.

### 4.7 7. Build Documentation Site

``` r
pkgdown::build_site()
```

### 4.8 8. Share and Publish

``` r
# Push to GitHub
# The pkgdown site can be automatically deployed to GitHub Pages
# using GitHub Actions
```

## 5 Organizing scripts

Just as your data “flows” through your project, data should flow naturally through a script. Very generally, you want to:

1.  describe the work completed in the script in a comment header
2.  source your configuration file (`0-config.R`)
3.  load all your data
4.  do all your analysis/computation
5.  save your data.

Each of these sections should be “chunked together” using comments. See [this file](https://github.com/kmishra9/Flu-Absenteeism/blob/master/Master's%20Thesis%20-%20Spatial%20Epidemiology%20of%20Influenza/2a%20-%20Statistical-Inputs.R) for a good example of how to cleanly organize a file in a way that follows this “flow” and functionally separate pieces of code that are doing different things.

## 6 Testing Requirements

**ALWAYS establish tests BEFORE modifying functions.** This ensures changes preserve existing behavior and new behavior is correctly validated.

### 6.1 Add New Tests for New Features

When a PR adds a feature, give it a new test rather than editing an existing test’s inputs or expectations to also cover it. Repurposing a test this way folds two changes into one diff — the reviewer can no longer tell, at a glance, whether the edited assertions still protect the old behavior or now only protect the new one.

For example, suppose a `run_model()` test originally covered the `"power"` method and gets edited in place to cover `"exponential"` instead, rather than gaining a new test alongside it:

``` r
# Avoid --- repurposing an existing test to also cover a new method
test_that("run_model produces expected output", {
  result <- run_model(data, method = "exponential") # was "power"
  expect_snapshot_value(result)
})

# Preferred --- a new test for the new feature
test_that("run_model handles the exponential method", {
  result <- run_model(data, method = "exponential")
  expect_snapshot_value(result)
})
```

If the new feature makes an existing test redundant, leave that redundancy alone for now. Remove or consolidate redundant tests in a separate, focused PR, so a reviewer can evaluate “does the new feature work” and “which old tests are now redundant” as two independent questions.

### 6.2 When to Use Snapshot Tests

Use snapshot tests (`expect_snapshot()`, `expect_snapshot_value()`) when:

- Testing complex data structures (data frames, lists, model outputs)
- Validating statistical results where exact values may vary slightly
- Output format stability is important

``` r
test_that("prep_study_data produces expected structure", {
  result <- prep_study_data(raw_data)
  expect_snapshot_value(result, style = "serialize")
})
```

The Morrison Lab’s [`{snapr}`](https://morrison-lab.github.io/snapr/) package (on [CRAN](https://cran.r-project.org/package=snapr)) adds convenience wrappers on top of [`{testthat}`](https://testthat.r-lib.org/)’s snapshot functions: `expect_snapshot_data()` for data frames (adapted, with permission, from the [`{ssdtools}`](https://cran.r-project.org/package=ssdtools) package) and `expect_snapshot_object()`, which generalizes it to any R object.

``` r
test_that("prep_study_data output is stable", {
  result <- prep_study_data(raw_data)
  snapr::expect_snapshot_data(result, name = "prepped_study_data")
})
```

### 6.3 When to Use Explicit Value Tests

Use explicit tests (`expect_equal()`, `expect_identical()`) when:

- Testing simple scalar outputs
- Validating specific numeric thresholds
- Testing Boolean returns or categorical outputs

``` r
test_that("calculate_mean returns correct value", {
  expect_equal(calculate_mean(c(1, 2, 3)), 2)
  expect_equal(calculate_ratio(3, 7), 0.4285714, tolerance = 1e-6)
})
```

### 6.4 Choosing Between Snapshot and Explicit Tests

The two styles answer different questions. A snapshot test asks “does this output still match what it looked like before?”; an explicit test asks “does this specific property equal this exact value?”. That difference drives every practical trade-off, as [Table 1](#tbl-snapshot-vs-explicit) summarizes:

|  | Snapshot test | Explicit test |
|----|----|----|
| Conciseness | High: one snapshot call pins the whole output, standing in for a long list of assertions, and the first run records the reference automatically | Lower: you write an assertion per property you care about, which adds up fast for complex outputs |
| Readability | Lower: the test shows *that* output is pinned, not *why* | Higher: each assertion documents an intended behavior |
| When output legitimately changes | One review-and-accept of the new snapshot | Rewrite the affected assertions by hand |
| Failure diagnosis | A diff of the whole output; the relevant change may be buried | Points at the exact property that broke |

Table 1: Trade-offs between snapshot and explicit tests

Each style has a characteristic failure mode to guard against:

- **Snapshot blindness.** Because a snapshot diff can be long, it is tempting to accept an updated snapshot without reading it — which silently converts a regression into the new expected output. Treat every `testthat::snapshot_accept()` like a code review: read the diff (`testthat::snapshot_review()`) before accepting.
- **Brittle snapshots.** Non-deterministic output (timestamps, random numbers, file paths) makes a snapshot fail on every run; seed or fix the inputs first (see the seeding advice under [Section 6.6](#sec-testing-best-practices)).
- **Assertion sprawl.** Explicitly asserting every field of a large object takes a page of fragile code — exactly the case where one snapshot is clearer.
- **Over-specified assertions.** Explicit tests pinned to incidental details (element order that doesn’t matter, formatting) fail on harmless refactors and train you to distrust them.

In practice the strongest suites combine both: explicit assertions pin the core logic (the value a calculation must produce, the condition an input must trigger), and a snapshot guards the surrounding large structure (the full prepared data frame, a printed summary) against unnoticed drift. The [`{testthat}` snapshotting vignette](https://testthat.r-lib.org/articles/snapshotting.html) covers the workflow — recording, reviewing, and accepting snapshots — in more depth. Indrajeet Patil’s slides, [Introduction to Snapshot Testing in R](https://www.indrapatil.com/intro-to-snapshot-testing/), show examples for text output, plots, and Shiny apps.

### 6.5 Testing Plots

To test a function that draws a plot, use `expect_doppelganger()` from [`{vdiffr}`](https://vdiffr.r-lib.org/). The first run saves the plot as an SVG file. Commit that file, which is under `tests/testthat/_snaps/`, so that continuous integration has something to compare with. Later runs fail if the plot has changed:

``` r
test_that("plot_incidence draws one line per age group", {
  vdiffr::expect_doppelganger(
    title = "incidence by age group",
    fig = plot_incidence(example_data)
  )
})
```

- Give each plot its own `title`, because the title becomes the file name.
- For a base R plot, pass a function: `fig = function() plot(1:3)`.
- [Set a seed](#sec-local-seed) first if the plot uses random numbers, such as jittered points.
- Look at the old and new plots with `testthat::snapshot_review()` before you accept a change.
- By default, a changed plot fails the test on your computer and in continuous integration, but not on CRAN.

A plot test tells you that the picture changed, not that the numbers are right. Test the function that prepares the plot’s data separately. See the [`expect_doppelganger()` reference](https://vdiffr.r-lib.org/reference/expect_doppelganger.html) for the other options.

### 6.6 Testing Best Practices

- **Seed randomness**: Use `withr::local_seed()` for reproducible tests (see [Section 6.7](#sec-local-seed))
- **Use small test cases**: Keep tests fast
- **Test edge cases**: Missing values, empty inputs, boundary conditions
- **Test errors**: Verify functions fail appropriately with invalid input

When testing conditions with [`{testthat}`](https://testthat.r-lib.org/), assert on the condition `class` whenever possible. Message text (`regexp`) can be checked as a secondary assertion, but should not be the only signal.

``` r
test_that("prep_study_data handles edge cases", {
  # Empty input
  expect_error(
    prep_study_data(data.frame()),
    class = "prep_study_data_empty_input_error"
  )

  # Missing required columns
  expect_error(
    prep_study_data(data.frame(x = 1)),
    class = "prep_study_data_missing_columns_error",
    regexp = "Missing required columns"
  )

  # Valid input with missing values
  result <- prep_study_data(data.frame(
    id = 1:3,
    value = c(1, NA, 3)
  ))
  expect_true(all(!is.na(result$value)))
})
```

### 6.7 Setting a Seed Inside a Function

`set.seed()` changes the random numbers for the rest of the session, so calling it inside a function or a test affects code that runs afterwards. `withr::local_seed()` sets the seed only until the function or test ends, and then puts the earlier random number state back:

``` r
draw <- function() rnorm(1)
seeded_draw <- function() {
  withr::local_seed(1)
  draw()
}

seeded_draw()
seeded_draw()
draw()
```

The two calls to `seeded_draw()` return the same number. The seed reaches `draw()` there, because it applies to every function called from the one that sets it. The last line calls `draw()` directly, so it is not seeded and returns a new number each time.

## 7 Test-Driven Development

[Test-driven development (TDD)](https://en.wikipedia.org/wiki/Test-driven_development) inverts the usual order of coding and testing: you write the test for a behavior *before* writing the code that implements it. The practice was popularized by Kent Beck, who developed it as part of extreme programming and described it in *Test-Driven Development: By Example* (2002).

Work proceeds in a short, repeated cycle (often called *red-green-refactor*):

1.  **Red.** Write a small test for the next behavior you want, and run it to confirm it fails — this proves the test can actually detect the missing behavior.
2.  **Green.** Write the simplest code that makes the test pass, resisting the urge to build ahead of the tests.
3.  **Refactor.** Clean up the code (and the tests) while everything stays green, leaning on the tests to catch anything the cleanup breaks.

Why it helps:

- The test pins down what the function *should* do before you are invested in what it happens to do, turning requirements into executable checks.
- Every unit of behavior ends up covered by construction, so later changes get regression protection for free.
- Code written to be testable tends toward small, single-purpose functions with explicit inputs and outputs — the same design the function-decomposition guidance ([Section 19](#sec-function-decomposition)) pushes toward.

You do not have to practice strict TDD to benefit from it. The testing guidance ([Section 6](#sec-r-testing)) already applies its core move — establish tests *before* modifying existing functions — and writing the test first is just that same discipline applied to new code as well. In R packages, the mechanics are light: `usethis::use_test()` creates the matching [`{testthat}`](https://testthat.r-lib.org/) test file, and `devtools::test()` runs the suite (see [R Packages, ch. “Testing basics”](https://r-pkgs.org/testing-basics.html)).

## 8 Benchmarking

> **NOTE:**
>
> This section draws from the [Measuring Performance](https://adv-r.hadley.nz/perf-measure.html) and [Improving Performance](https://adv-r.hadley.nz/perf-improve.html) chapters in *Advanced R* by Hadley Wickham, along with documentation for [`{bench}`](https://bench.r-lib.org/) and [`{profvis}`](https://profvis.r-lib.org/).

Performance optimization starts with measurement. Benchmarking helps identify bottlenecks, compare alternative implementations, and ensure your code meets performance requirements. This section covers when and how to benchmark R code, with a focus on integration with package development workflows.

### 8.1 When to Benchmark

Benchmark when:

- **Choosing between implementations**: Compare different approaches to the same problem
- **Optimizing critical paths**: Identify and improve performance bottlenecks
- **Preventing regressions**: Ensure new code doesn’t slow down existing functionality
- **Processing large datasets**: Verify scalability for biostatistics/epidemiology workflows
- **Implementing computational methods**: Test algorithms involving bootstrapping, simulation, or resampling

Don’t benchmark prematurely. Write correct, readable code first, then measure to find what actually needs optimization.

### 8.2 Setting Up Benchmarking Infrastructure

Organize benchmarking code separately from unit tests:

    mypackage/
      tests/
        testthat/          # Unit tests (run by R CMD check)
        benchmarks/        # Benchmarking scripts (run manually or in CI)
          01-data-prep.R
          02-analysis.R

Add benchmarking dependencies to `DESCRIPTION`:

``` r
# Add bench and profvis as development dependencies
usethis::use_package("bench", type = "Suggests")
usethis::use_package("profvis", type = "Suggests")

# Add any packages used in benchmarks
# For example, if comparing with data.table or gbm:
# usethis::use_package("data.table", type = "Suggests")
# usethis::use_package("gbm", type = "Suggests")
```

Create a benchmark template:

``` r
# tests/benchmarks/01-data-prep.R
library(bench)
library(mypackage)

# Generate test data
n <- 10000
test_data <- data.frame(
  id = 1:n,
  exposure = rnorm(n),
  outcome = rbinom(n, 1, 0.3)
)

# Compare implementations
results <- bench::mark(
  original = prep_data_v1(test_data),
  optimized = prep_data_v2(test_data),
  check = FALSE,  # Set TRUE to verify outputs are identical
  iterations = 100,
  time_unit = "ms"
)

print(results)
```

### 8.3 Using bench for Performance Comparisons

[`{bench}`](https://bench.r-lib.org/) provides accurate performance measurements and makes it easy to compare multiple implementations.

**Basic usage:**

``` r
library(bench)

# Compare different approaches
results <- bench::mark(
  base_subset = data[data$group == "treatment", ],
  dplyr_filter = dplyr::filter(data, group == "treatment"),
  data.table = dt[group == "treatment"],
  iterations = 100
)

# View results
print(results)
#> # A tibble: 3 x 6
#>   expression        min   median `itr/sec` mem_alloc `gc/sec`
#>   <bch:expr>   <bch:tm> <bch:tm>     <dbl> <bch:byt>    <dbl>
#> 1 base_subset    1.2ms    1.4ms       714.    1.5MB     2.14
#> 2 dplyr_filter   2.1ms    2.3ms       435.    2.1MB     4.35
#> 3 data.table   850.0us  950.0us      1053.  800.0KB     0.00

# Plot results
plot(results)
```

**Key features:**

- **Accurate timing**: Accounts for overhead and runs multiple iterations
- **Memory tracking**: Shows memory allocation for each approach
- **Garbage collection**: Reports GC frequency
- **Output verification**: Optional checking that all implementations produce identical results

**Example for biostatistics workflow:**

``` r
# Compare propensity score estimation methods
library(bench)

# Simulate cohort data
n <- 5000
cohort <- data.frame(
  age = rnorm(n, 50, 15),
  bmi = rnorm(n, 27, 5),
  treatment = rbinom(n, 1, 0.5),
  outcome = rbinom(n, 1, 0.3)
)

# Note: Install gbm first if not already installed
# usethis::use_package("gbm", type = "Suggests")

# Compare GLM vs GBM for propensity scores
ps_benchmark <- bench::mark(
  glm_method = {
    model <- glm(
      treatment ~ age + bmi,
      data = cohort,
      family = binomial()
    )
    predict(model, type = "response")
  },
  gbm_method = {
    model <- gbm::gbm(
      treatment ~ age + bmi,
      data = cohort,
      distribution = "bernoulli",
      n.trees = 100,
      verbose = FALSE
    )
    predict(
      model,
      n.trees = 100,
      type = "response"
    )
  },
  check = FALSE,
  iterations = 50
)

print(ps_benchmark)
```

### 8.4 Using profvis for Memory and CPU Profiling

[`{profvis}`](https://profvis.r-lib.org/) identifies where your code spends time and allocates memory. Use it to find bottlenecks in existing functions.

**Basic usage:**

``` r
library(profvis)

# Profile a function
profvis({
  data <- prep_study_data(raw_data)
  results <- run_primary_analysis(data)
})
```

The profvis output shows:

- **Flame graph**: Visual representation of time spent in each function
- **Data view**: Line-by-line time and memory usage
- **Memory profile**: Allocation patterns over time

**Example for data preparation:**

``` r
library(profvis)

profvis({
  # Profile data cleaning pipeline
  cleaned <- raw_data |>
    dplyr::filter(!is.na(id)) |>
    dplyr::mutate(
      age_group = cut(age, breaks = c(0, 18, 65, Inf)),
      bmi_category = cut(bmi, breaks = c(0, 18.5, 25, 30, Inf))
    ) |>
    dplyr::left_join(exposure_data, by = "id") |>
    dplyr::group_by(age_group) |>
    dplyr::summarize(
      n = n(),
      mean_bmi = mean(bmi, na.rm = TRUE)
    )
})
```

**Interpreting profvis output:**

- **Wide bars**: Functions taking substantial time
- **Tall stacks**: Deep call chains (potential for simplification)
- **Memory spikes**: Large allocations (consider chunking or data.table)

**Common bottlenecks in epidemiology code:**

- Repeated subsetting operations -\> Use data.table or pre-filter
- Growing objects in loops -\> Pre-allocate vectors
- Complex joins on large datasets -\> Index properly or use data.table
- Unnecessary copies -\> Use reference semantics where appropriate

### 8.5 Integration with Package Development Workflow

Integrate benchmarking into your development cycle:

**1. Benchmark before optimization:**

``` r
# tests/benchmarks/baseline.R
# Run this before making changes to establish baseline

library(bench)
library(mypackage)

baseline <- bench::mark(
  current_implementation = analyze_cohort(test_data),
  iterations = 100
)

saveRDS(baseline, "tests/benchmarks/baseline.rds")
```

**2. Profile to identify bottlenecks:**

``` r
library(profvis)

profvis({
  analyze_cohort(test_data)
})
# Identify which functions are slow
```

**3. Optimize and re-benchmark:**

``` r
# After optimization
library(bench)

baseline <- readRDS("tests/benchmarks/baseline.rds")

comparison <- bench::mark(
  baseline = analyze_cohort_v1(test_data),
  optimized = analyze_cohort_v2(test_data),
  check = FALSE,
  iterations = 100
)

print(comparison)
```

**4. Document performance characteristics:**

``` r
#' Analyze cohort data
#'
#' @param data A data frame with cohort information
#' @return Analysis results
#'
#' @details
#' Performance characteristics (as of 2025-01):
#' - Typical runtime: ~50ms for 10,000 observations
#' - Memory usage: ~5MB per 10,000 observations
#' - Scales linearly with sample size
#'
#' @examples
#' \dontrun{
#' results <- analyze_cohort(cohort_data)
#' }
#' @export
analyze_cohort <- function(data) {
  # Implementation
}
```

### 8.6 CI/CD Integration for Automated Benchmarking

Set up GitHub Actions to track performance over time.

**Create `.github/workflows/benchmark.yaml`:**

``` yaml
name: Benchmark

on:
  pull_request:
    branches: [main, master]
  workflow_dispatch:  # Manual trigger

jobs:
  benchmark:
    runs-on: ubuntu-latest
    
    steps:
      - uses: actions/checkout@v4
      
      - uses: r-lib/actions/setup-r@v2
        with:
          use-public-rspm: true
      
      - uses: r-lib/actions/setup-r-dependencies@v2
        with:
          extra-packages: any::bench, any::profvis
      
      - name: Run benchmarks
        run: |
          library(bench)
          library(mypackage)
          
          # Create benchmarks directory if it doesn't exist
          dir.create(
            "tests/benchmarks",
            recursive = TRUE,
            showWarnings = FALSE
          )
          
          # Generate test data (or load existing test data)
          test_data <- generate_test_cohort(n = 10000)
          
          # Run benchmark
          results <- bench::mark(
            current_implementation = analyze_cohort(test_data),
            iterations = 100
          )
          
          # Save results
          saveRDS(results, "tests/benchmarks/current.rds")
        shell: Rscript {0}
      
      - name: Compare with baseline
        run: |
          # Load baseline and current results
          baseline <- readRDS("tests/benchmarks/baseline.rds")
          current <- readRDS("tests/benchmarks/current.rds")
          
          # Calculate percentage change in median time
          baseline_time <- as.numeric(baseline$median[1])
          current_time <- as.numeric(current$median[1])
          pct_change <- (current_time - baseline_time) / baseline_time * 100
          
          # Report results
          cat(sprintf("Performance change: %.1f%%\n", pct_change))
          
          # Fail if performance degrades by >10%
          if (pct_change > 10) {
            stop(sprintf("Performance regression: %.1f%% slower", pct_change))
          }
        shell: Rscript {0}
```

**Key considerations for CI benchmarks:**

- **Variability**: CI runners have variable performance; use thresholds (e.g., \>10% regression)
- **Baseline storage**: Commit baseline results or use GitHub Actions artifacts
- **Selective running**: Only benchmark on specific branches or when performance-critical files change
- **Manual triggers**: Use `workflow_dispatch` for on-demand benchmarking
- **Security**: For production workflows, consider pinning action versions to commit SHAs instead of tags (see the [wai site’s “Best Practices for Safe and Successful Use” section](https://morrison-lab.github.io/wai/chapters/coding-agents.html#sec-ai-best-practices))

**Alternative: Comment benchmark results on PRs:**

Use the [`{touchstone}`](https://github.com/lorenzwalthert/touchstone) package for more sophisticated CI benchmarking with automated PR comments.

### 8.7 Performance Testing with testthat

For critical performance requirements, add performance tests to your test suite.

**Example performance test:**

``` r
# tests/testthat/test-performance.R

test_that("data preparation meets performance requirements", {
  skip_on_cran()  # Skip on CRAN (timing-based tests can be flaky)
  
  # Run on CI only if BENCHMARK_ON_CI is set
  if (identical(Sys.getenv("CI"), "true") && 
      !identical(Sys.getenv("BENCHMARK_ON_CI"), "true")) {
    skip("Skipping performance test on CI")
  }
  
  n <- 10000
  test_data <- generate_test_cohort(n)
  
  # Measure execution time
  timing <- bench::mark(
    prep_study_data(test_data),
    iterations = 10,
    check = FALSE
  )
  
  # Require median time under threshold
  max_time_ms <- 100
  median_time_ms <- as.numeric(timing$median) * 1000
  
  expect_true(
    median_time_ms < max_time_ms,
    info = sprintf(
      "prep_study_data took %.1f ms (threshold: %.1f ms)",
      median_time_ms,
      max_time_ms
    )
  )
})

test_that("analysis scales linearly with sample size", {
  skip_on_cran()
  
  # Run on CI only if BENCHMARK_ON_CI is set
  if (identical(Sys.getenv("CI"), "true") && 
      !identical(Sys.getenv("BENCHMARK_ON_CI"), "true")) {
    skip("Skipping performance test on CI")
  }
  
  # Test at different sample sizes
  sizes <- c(1000, 5000, 10000)
  
  timings <- vapply(sizes, function(n) {
    data <- generate_test_cohort(n)
    result <- bench::mark(
      analyze_cohort(data),
      iterations = 10
    )
    as.numeric(result$median)
  }, numeric(1))
  
  # Check approximate linearity (R^2 > 0.95)
  model <- lm(timings ~ sizes)
  r_squared <- summary(model)$r.squared
  
  expect_true(
    r_squared > 0.95,
    info = sprintf("Scaling R^2 = %.3f (expected > 0.95)", r_squared)
  )
})
```

**When to use performance tests:**

- Functions with documented performance requirements
- Critical paths that must stay fast
- Code that processes large datasets

**When not to use performance tests:**

- Functions without specific performance needs
- Tests that would be flaky due to system variability
- Development environments with limited resources

See [Section 6](#sec-r-testing) for more on testing with [`{testthat}`](https://testthat.r-lib.org/).

### 8.8 Best Practices

**Focus benchmarks on realistic scenarios:**

``` r
# Good: Realistic data size
n <- 50000  # Typical cohort size in a large study
test_data <- generate_realistic_cohort(n)

# Avoid: Unrealistically small data
n <- 10
```

**Establish baselines:**

Before optimizing, measure current performance to understand the improvement.

``` r
# Document baseline
baseline <- bench::mark(current_implementation(data), iterations = 100)
saveRDS(baseline, "benchmarks/baseline-2025-01.rds")
```

**Compare on equal footing:**

``` r
# Good: Same random seed, same data
set.seed(123)
data <- generate_test_data(10000)

bench::mark(
  method_a = analyze_a(data),
  method_b = analyze_b(data),
  check = FALSE
)

# Avoid: Different random data
bench::mark(
  method_a = analyze_a(generate_test_data(10000)),
  method_b = analyze_b(generate_test_data(10000))
)
```

**Benchmark critical paths only:**

Don’t optimize everything—focus on code that:

- Runs frequently
- Processes large datasets
- Is called in loops or simulations
- Has noticeable user-facing delays

**Use appropriate sample sizes:**

``` r
# For data prep: use typical dataset size
cohort_data <- generate_cohort(n = 50000)

# For simulation: use realistic iteration counts
n_iterations <- 1000
```

**Document optimization decisions:**

``` r
# In package documentation or vignette

# We use data.table for joins because:
# - Benchmarks show 5x speedup over dplyr for n > 100,000
# - Typical cohort sizes: 50,000 - 500,000 observations
# - See tests/benchmarks/join-comparison.R for details
```

### 8.9 Additional Resources

- [`{bench}`](https://bench.r-lib.org/) - Accurate benchmarking
- [`{profvis}`](https://profvis.r-lib.org/) - Interactive profiling
- [`{memoise}`](https://memoise.r-lib.org/) - Function-call caching to eliminate repeated bottlenecks ([Section 39.2](#sec-memoise))
- [Measuring Performance](https://adv-r.hadley.nz/perf-measure.html) chapter in Advanced R
- [Improving Performance](https://adv-r.hadley.nz/perf-improve.html) chapter in Advanced R
- [`{touchstone}`](https://github.com/lorenzwalthert/touchstone) - CI benchmarking with PR comments

## 9 Iterative Operations

Repeated computations come in two kinds, and the difference decides whether you can run them in parallel:

- Replications are independent of each other, so they can run in any order, or at the same time. Examples are bootstrap samples, simulated data sets, and one analysis for each outcome.
- Iterations each start from the result of the one before, so they must run in order. Examples are the steps of an optimizer and the draws of a Markov chain Monte Carlo (MCMC) sampler.

One program can hold both. When you run four MCMC chains, the chains are replications and can run at the same time, but the draws inside each chain are iterations.

People often call any repeated computation “iteration”, but `lapply()`, `purrr::map()`, and the similar functions in this section run replications. Write iterations as a loop, or with [`purrr::accumulate()`](https://purrr.tidyverse.org/reference/accumulate.html), which passes each result to the next step.

When applying analyses with different variations (outcomes, exposures, subgroups), use functional programming approaches:

### 9.1 `lapply()` and `sapply()`

``` r
# Apply function to each element
results <- lapply(outcomes, function(y) {
  run_analysis(data, outcome = y)
})

# Simplify to vector if possible
summary_stats <- sapply(data_list, mean)
```

### 9.2 `purrr::map()` Family

The `purrr` package provides type-stable alternatives:

``` r
library(purrr)

# Always returns a list
results <- map(outcomes, ~ run_analysis(data, outcome = .x))

# Type-specific variants
means <- map_dbl(data_list, mean)        # Returns numeric vector
models <- map(splits, ~ lm(y ~ x, data = .x))  # Returns list of models
```

### 9.3 `base::Vectorize()` vs `purrr::map_*()`

`base::Vectorize()` and [`{purrr}`](https://purrr.tidyverse.org/) solve different problems.

- Use `base::Vectorize()` when you already have a scalar function and want a quick base-R wrapper that accepts vector inputs.
- Use `purrr::map_*()` when you are iterating over lists or list-columns and want explicit, type-stable outputs (`map_dbl()`, `map_int()`, etc.) that compose naturally in tidyverse pipelines.

`base::Vectorize()` is often convenient for small, local wrappers. In contrast, [`{purrr}`](https://purrr.tidyverse.org/) is usually more idiomatic for analysis workflows because output types are explicit and iteration intent is clearer.

Also note that neither approach is parallel by default. For parallel execution, use `furrr::future_map()` from [`{furrr}`](https://furrr.futureverse.org/). If the function uses random numbers, also pass [`.options = furrr::furrr_options(seed = TRUE)`](https://furrr.futureverse.org/reference/furrr_options.html), which gives each replication its own reproducible stream of random numbers.

### 9.4 `purrr::pmap()` for Multiple Arguments

When iterating over multiple parameter lists:

``` r
params <- tibble(
  outcome = c("outcome1", "outcome2", "outcome3"),
  exposure = c("exp1", "exp2", "exp3"),
  covariate_set = list(c("age", "sex"), c("age"), c("age", "sex", "bmi"))
)

results <- pmap(params, function(outcome, exposure, covariate_set) {
  run_analysis(
    data = study_data,
    outcome = outcome,
    exposure = exposure,
    covariates = covariate_set
  )
})
```

### 9.5 Parallel Processing

For computationally intensive work, use `future` and `furrr`:

``` r
library(future)
library(furrr)

# Set up parallel processing
plan(multisession, workers = availableCores() - 1)

# Parallel version of map()
results <- future_map(large_list, time_consuming_function, .progress = TRUE)
```

### 9.6 Simulation Studies

A [simulation study](https://morrison-lab.github.io/sds/simulation-studies.html#def-simulation-study) applies a statistical method to many simulated data sets whose true values are known, to measure how well the method works. Each simulated data set and its analysis form one replication, so you can run the replications [at the same time](#sec-iteration).

Organize the code around that structure:

- **Write one function for each step.** One function simulates a data set. Another analyzes a data set, and never sees the true values. A third runs one replication by calling the other two.
- **Return and save one row per replication.** Then you can add a new summary without running the simulation again.
- **Set the seed once, for the whole study.** Setting it again inside each replication can make replications share random numbers ([Morris et al. 2019](#ref-morris2019simulation)).
- **Start small.** Run a few replications. Read their rows before you run thousands.

This study asks how often a 95% confidence interval for a mean contains the true mean, when the data are 20 waiting times from an exponential distribution, which is skewed. First, write the three functions:

``` r
simulate_waiting_times <- function(sample_size) {
  stats::rexp(sample_size, rate = 1)
}

estimate_mean <- function(times) {
  test <- stats::t.test(times)
  tibble::tibble(
    estimate = mean(times),
    lower = test$conf.int[1],
    upper = test$conf.int[2]
  )
}

# future_map() passes the replication's number as the first argument
run_replication <- function(replication, sample_size) {
  times <- simulate_waiting_times(sample_size)
  estimate_mean(times)
}
```

Then run the replications in parallel, and save their rows:

``` r
future::plan(future::multisession, workers = 2)

replications <- furrr::future_map(
  seq_len(5000),
  run_replication,
  sample_size = 20,
  .options = furrr::furrr_options(seed = 2026)
) |>
  purrr::list_rbind(names_to = "replication")

saveRDS(replications, "replications.rds")
```

Last, compare the rows with the true mean of 1:

``` r
performance <- replications |>
  dplyr::summarize(
    n_replications = dplyr::n(),
    coverage = mean(lower <= 1 & 1 <= upper),
    monte_carlo_se = sqrt(coverage * (1 - coverage) / n_replications)
  )
```

The intervals contain the true mean in 91.8% of the replications, not 95%. The [Monte Carlo standard error](https://morrison-lab.github.io/sds/simulation-studies.html#def-monte-carlo-standard-error) is 0.4 percentage points, so 5000 replications are enough to show the shortfall.

[A tutorial in *Statistics in Medicine*](https://pmc.ncbi.nlm.nih.gov/articles/PMC6492164/) explains how to plan a simulation study, code it, and report its results ([Morris et al. 2019](#ref-morris2019simulation)).

## 10 Reading and Saving Data

### 10.1 RDS Files (Preferred)

Use RDS format for R objects:

``` r
# Save single object
readr::write_rds(analysis_results, here("results", "analysis.rds"))

# Read back
results <- readr::read_rds(here("results", "analysis.rds"))
```

**Avoid `.RData` files**. The base R function `save()` serializes several objects into one `.RData` file, and `load()` restores every object in it under its original name. That causes three problems:

- You can’t control object names when loading.
- You can’t load individual objects.
- Older code becomes hard to follow, because it is not clear which objects a `load()` call creates.

> **NOTE:**
>
> If you have many related R objects that you would otherwise save together with `save()`, put them in a named list and save that list as one RDS file.

### 10.2 Data Files Inside a Package

An R package keeps the datasets that it offers to users in its `data/` folder. Those files are `.rda` files, which is another name for `.RData`. `usethis::use_data()` creates them, one dataset in each file. Packages are the one place where the `.rda` format is the normal choice. Data that only the package’s own functions use goes in `R/sysdata.rda`, which `usethis::use_data(internal = TRUE)` creates.

The `data/` folder has one advantage and two drawbacks:

- `devtools::load_all()` makes the datasets available without any further code.
- For the same reason, a script never shows where the data came from, which can confuse someone who reads it.
- Each dataset needs a documentation page. Without one, `R CMD check` gives a warning.

Never put private data in a package, because everyone who installs the package gets a copy. Keep it outside the repository, and read it with `readr::read_rds()`, so that the script shows the step.

### 10.3 CSV Files

For tabular data that may be shared with non-R users:

``` r
# Write
readr::write_csv(data, here("data-raw", "clean_data.csv"))

# Read
data <- readr::read_csv(here("data-raw", "clean_data.csv"))

# For very large files, use data.table
data.table::fwrite(large_data, here("data-raw", "big_file.csv"))
data <- data.table::fread(here("data-raw", "big_file.csv"))
```

`readr::read_csv()` and `readr::write_csv()` are much faster than base R’s `read.csv()` and `write.csv()`. For very large files (several gigabytes), `data.table::fread()` and `data.table::fwrite()` are faster still.

## 11 Version Control and Collaboration

### 11.1 Git Branches and Tags

To understand how Git tracks history, think of commits as Polaroid snapshots of your repository connected to their parent snapshots by strings. Branches and tags are both labels (like sticky notes) pointing to specific snapshots in this history graph:

- **Branches are movable labels**: A branch label points to the latest commit in a line of development. When you make a new commit while working on a branch, Git automatically advances the branch label forward to point to the new commit. Think of a branch as a sticky note that moves automatically as history grows.
- **Tags are permanent labels**: A tag marks a specific point in time (such as a published release like `v1.0.0` or a manuscript submission). Tags do not move when new commits are added; they remain anchored to their specific commit. Git provides two types of tags: *lightweight tags* (simple references directly pointing to a commit) and *annotated tags* (full Git objects storing a tagger identity, timestamp, and release message; recommended for official versions and public releases).

For deeper background on Git’s object model and branching mechanisms, consult the official [Git Branching in a Nutshell](https://git-scm.com/book/en/v2/Git-Branching-Branches-in-a-Nutshell) and [Git Tagging](https://git-scm.com/book/en/v2/Git-Basics-Tagging) guides in *Pro Git* by Scott Chacon and Ben Straub.

#### Practical branch and tag commands

``` bash
# Create and switch to a new feature branch
git switch -c feat/new-analysis

# Publish the feature branch to GitHub and set upstream tracking
git push -u origin feat/new-analysis

# View all local and remote-tracking branches
git branch -a

# Create a lightweight tag at the current commit
git tag v0.1.0

# Create an annotated tag with a release message (recommended for releases)
git tag -a v1.0.0 -m "Release version 1.0.0"

# Push a specific tag to GitHub
git push origin v1.0.0

# Push reachable annotated tags alongside branch commits (safer than pushing all tags)
git push --follow-tags
```

### 11.2 Git Submodules

A submodule is a Git repository inside another Git repository. Use one when several projects need the same files and you want each project to choose when it takes a new version. For example, this site keeps its shared math macros in a submodule called [`macros`](https://github.com/Morrison-Lab/macros).

The outer repository does not store the submodule’s files. It stores only the submodule’s address and the ID of one commit. This design explains most of the surprises below.

#### Everyday Commands

| Task | Command |
|----|----|
| Clone a repository and its submodules | `git clone --recurse-submodules <url>` |
| Fill in empty submodule folders, or match the recorded commits after a pull | `git submodule update --init --recursive` |
| Move a submodule to the newest commit on its remote branch | `git submodule update --remote <path>` |
| Add a submodule | `git submodule add <url> <path>` |

Table 2: Git submodule commands

#### Common Surprises

- **The folder is empty.** A plain `git clone` creates the submodule’s folder but does not fill it. Run `git submodule update --init --recursive`.
- **`git submodule update` does not bring in new work.** It checks out the commit that the outer repository records, even if the submodule has newer ones. To move to the newest commit, add `--remote`, and then commit the changed submodule folder in the outer repository.
- **A pull leaves the submodule looking modified.** `git pull` can change the recorded commit without changing the submodule’s files. Run `git submodule update --init --recursive` before you commit anything, or you could set the submodule back to its old version by accident.
- **Your changes belong to the other repository.** When you edit a file inside the submodule, commit and push it from inside that folder.
- **Commits inside a submodule can get left behind.** `git submodule update` leaves the submodule on no branch. If you commit there and then update again, Git moves to the recorded commit and no branch holds your work. Create or switch to a branch inside the submodule before you commit. If you have already lost track of a commit, `git reflog` inside the submodule lists it.
- **Other people cannot get the commit.** If you push the outer repository before you push the submodule, the outer one points to a commit that nobody else can download. Push the submodule first. `git push --recurse-submodules=check` refuses to push if you forgot.

For the full reference, see the [`git submodule` manual page](https://git-scm.com/docs/git-submodule).

### 11.3 Version Numbers

Follow semantic versioning (MAJOR.MINOR.PATCH):

- Development versions: `0.0.0.9000`, `0.0.0.9001`, etc.
- First release: `0.1.0`
- Bug fixes: increment PATCH (e.g., `0.1.0` → `0.1.1`)
- New features: increment MINOR (e.g., `0.1.1` → `0.2.0`)
- Breaking changes: increment MAJOR (e.g., `0.2.0` → `1.0.0`)

> **IMPORTANT:**
>
> Every merged change needs its own development version, so that a bug report can name the code it came from. If each pull request raises the version itself, any two open pull requests edit the same line of `DESCRIPTION`. If they raise it to different numbers, the second one to merge has a conflict. If they raise it to the same number, both merge, and two changes share one version. Choose one of these two ways for each repository:
>
> - **Automation raises the version after each merge (preferred).** Leave `Version:` alone in your pull request. For example, [`bump-dev-version`](https://morrison-lab.github.io/gha/reference/bump-dev-version.html) raises the development version on `main` after a merge, and [`version-check`](https://morrison-lab.github.io/gha/reference/version-check.html) fails a pull request that changes it.
> - **Each pull request raises the version.** Use this method where no automation exists. Before you merge, check that the version in `DESCRIPTION` is higher than the one on `main`.
>
> Either way, a maintainer sets the version for a release. With `version-check`, the release pull request needs the `no version increment` label.

``` r
# Raise the version by hand: for a release,
# or for a pull request in a repository without the automation
usethis::use_version()
```

See [R Packages - Version numbers](https://r-pkgs.org/lifecycle.html#sec-lifecycle-version-number) for full guidelines.

### 11.4 NEWS File

Document all user-facing changes in `NEWS.md`.

If every pull request adds a line at the top of `NEWS.md`, the pull requests can conflict with each other there too. A busy repository can avoid the conflicts with news fragments: each pull request adds one small file of its own, such as `news.d/faster-validation.changed.md`, and a maintainer collects the files into `NEWS.md` at release time. The [`assemble-news`](https://morrison-lab.github.io/gha/reference/assemble-news.html) action does the collecting. If the repository has a `news.d/` or `changelog.d/` folder, add a fragment there and do not edit `NEWS.md`. Otherwise, edit `NEWS.md` directly.

**Formatting conventions:**

- Use `(#123)` notation to link to related issues and pull requests (GitHub uses a shared number space for both)
- Use `@username` to credit **external** contributors only (not internal team members)

``` markdown
# myproject 0.2.0

## New features

- Added function for data validation (#45).
- Improved error messages (#52, @external-contributor).

## Bug fixes

- Fixed issue with missing values (#38).
- Corrected calculation error in summary stats (#41).
```

See [R Packages - NEWS.md](https://r-pkgs.org/other-markdown.html#sec-news) for full conventions.

### 11.5 README.Rmd and README.md

If your project uses `README.Rmd` (a README with executable R code), **always edit `README.Rmd`, never `README.md` directly.** `README.md` is auto-generated from `README.Rmd`.

To regenerate `README.md` after editing `README.Rmd`, use `devtools::build_readme()` (preferred for R packages):

``` r
devtools::build_readme()
```

Alternatively, you can use [`{rmarkdown}`](https://rmarkdown.rstudio.com/)’s `rmarkdown::render("README.Rmd")` if [`{devtools}`](https://devtools.r-lib.org/) is not available.

## 12 Quality Assurance Checklist

Before requesting human review on a pull request or finalizing analysis, verify:

All functions have complete roxygen2 documentation

All functions have corresponding tests

`devtools::document()` has been run

`devtools::test()` passes with no failures

`devtools::check()` passes with no errors, warnings, or notes

`lintr::lint_package()` shows no issues (or only acceptable ones); run `pkgload::load_all()` first so `object_usage_linter()` checks current source

`spelling::spell_check_package()` passes

Development version has been raised, if [this repository asks pull requests to raise it](#sec-development-version)

`NEWS.md` has been updated with changes, or a [news fragment](#sec-news-file) has been added

`README.Rmd` has been updated (if needed) and `README.md` regenerated via `devtools::build_readme()`

`pkgdown::build_site()` builds successfully

All changes committed and pushed to GitHub

Copilot review completed iteratively until no valuable suggestions remain (typically 1-3 iterations, with all comments addressed or dismissed)

## 13 Automated Code Styling

### 13.1 RStudio Built-in Formatting

Use RStudio’s built-in autoformatter (keyboard shortcut: `CMD-Shift-A` or `Ctrl-Shift-A`) to quickly format highlighted code.

### 13.2 styler Package

For automated styling of entire projects:

``` r
# Install styler
install.packages("styler")

# Style all files in R/ directory
styler::style_dir("R/")

# Style entire package
styler::style_pkg()

# Note: styler modifies files in-place
# Always use with version control so you can review changes
```

### 13.3 lintr Package

For checking code style without modifying files:

``` r
# Install lintr (and pkgload, used below)
install.packages(c("lintr", "pkgload"))

# For package code, load the package first so object_usage_linter()
# checks your current source (see the style guide for details)
pkgload::load_all()

# Lint the entire package
lintr::lint_package()

# Lint a specific file
lintr::lint("R/my_function.R")
```

The linter checks for:

- Unused variables
- Improper whitespace
- Line length issues
- Style guide violations

You can customize linting rules by creating a `.lintr` file in your project root.

### 13.4 jarl (Fast Rust-Powered Linter)

[`{jarl}`](https://jarl.etiennebacher.com/) is a high-performance R linter written in Rust by Etienne Bacher. It checks many common style and syntax rules significantly faster than `{lintr}`, making it well-suited for fast pre-commit hooks and large codebases.

See also [Automated Tools](../chapters/coding-style.llms.md#sec-style-auto-style).

## 14 Documenting your code

### 14.1 Function headers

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

### 14.2 Using `...` (dots) and `@inheritDotParams`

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

### 14.3 Documenting internal helpers: `@keywords internal` over `@noRd`

Document every function you write, including internal helpers that only your other package functions call. The question is *how* the documentation is exposed, not whether it exists.

A helper is kept internal by omitting `@export`, which leaves it out of the `export()` directives in `NAMESPACE` (the function is still in the package namespace, which is why `pkg:::fn` works). Once the function is non-exported, two roxygen tags control how its documentation is generated and indexed, and they behave differently:

| Tag | Generates an `.Rd` file? | Appears in pkgdown reference index? | Accessible via `?pkg:::fn`? |
|----|:--:|:--:|:--:|
| `@noRd` | No | No | No |
| `@keywords internal` | Yes | No | Yes |

Table 3: Comparison of `@noRd` and `@keywords internal` roxygen tags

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

### 14.4 Script headers

Every file in a project that doesn’t have roxygen function documentation should at least have a header that allows it to be interpreted on its own. It should include the name of the project and a short description for what this file (among the many in your project) does specifically. You may optionally wish to include the inputs and outputs of the script as well, though the next section makes this significantly less necessary.

    ################################################################################
    # @Organization - Example Organization
    # @Project - Example Project
    # @Description - This file is responsible for [...]
    ################################################################################

### 14.5 Sections and subsections

RStudio ([v1.4 or more recent](https://blog.rstudio.com/2020/12/02/rstudio-v1-4-preview-little-things/)) supports the use of sections and subsections. You can easily navigate through longer scripts using the navigation pane in RStudio. Create sections and subsections with comment lines like these:

    # Section -------

    ## Subsection -------

    ### Sub-subsection -------

### 14.6 Code folding

Consider using RStudio’s [code folding](https://support.posit.co/hc/en-us/articles/200484568-Code-Folding-and-Sections) feature to collapse and expand different sections of your code. Any comment line with at least four trailing dashes (-), equal signs (=), or pound signs (#) automatically creates a code section. The section headers shown above are examples.

### 14.7 Comments in the body of your code

Commenting your code is an important part of reproducibility and helps document your code for the future. When things change or break, you’ll be thankful for comments. There’s no need to comment excessively or unnecessarily, but a comment describing what a large or complex chunk of code does is always helpful. See [this file](https://github.com/kmishra9/Flu-Absenteeism/blob/master/Master's%20Thesis%20-%20Spatial%20Epidemiology%20of%20Influenza/1b%20-%20Map-Management.R) for an example of how to comment your code and notice that comments are always in the form of:

    # This is a comment -- first letter is capitalized and spaced away from the pound sign

### 14.8 Variable labels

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

#### Read labels from the data in plots and tables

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

## 15 Design Documentation with ADRs

An Architecture Decision Record (ADR) is a short, versioned document that captures a significant design decision: the context that forced the choice, the alternatives considered, the decision itself, and its consequences. Function-level documentation and inline comments explain *code*; an ADR explains a *decision* that shapes many files at once and would otherwise live only in someone’s memory or a long-merged pull request thread.

### 15.1 When to write one

Write an ADR for a non-obvious design choice that affects multiple files or systems: a concurrency or security trade-off, a data layout or dependency choice with long-term consequences, or a naming convention that needs justification. Routine choices that any reader would make the same way do not need one.

### 15.2 Recommended format

Use the four-part template from [Michael Nygard’s “Documenting Architecture Decisions”](https://cognitect.com/blog/2011/11/15/documenting-architecture-decisions):

- **Status**: proposed, accepted, deprecated, or superseded (with a pointer to the successor).
- **Context**: the forces at play — what problem existed and what constraints applied.
- **Decision**: what was chosen, stated in full sentences with an active voice (“We will …”).
- **Consequences**: what becomes easier, what becomes harder, and what future work the decision commits you to.

### 15.3 Where to store them

Keep ADRs in the repository they describe, as `docs/adr-<topic>.md` files (or a `docs/decisions/` directory once there are more than a few), so they are versioned, reviewable, and greppable alongside the code.

### 15.4 How to reference them from code

Point to the ADR with a terse inline comment — `# see docs/adr-<topic>.md, "<section>" section` — instead of duplicating the rationale in comments. This keeps scripts readable while making the full reasoning one hop away, and it means the rationale has one home to update when the decision changes.

### 15.5 Relationship to pull request descriptions

A PR description explains *why this change, now*, and effectively disappears from view once the PR merges; an ADR persists in the repository and keeps answering “why is it built this way?” long after the merge. When a PR implements a significant decision, write the ADR in that PR and let the PR description summarize and link to it.

## 16 Object naming

Generally we recommend using nouns for objects and verbs for functions. This is because functions are performing actions, while objects are not.

Try to make your variable names both more expressive and more explicit. Being a bit more verbose is useful and easy in the age of autocompletion! For example, instead of naming a variable `vaxcov_1718`, try naming it `vaccination_coverage_2017_18`. Similarly, `flu_res` could be named `absentee_flu_residuals`, making your code more readable and explicit.

- For more help, check out [Be Expressive: How to Give Your Variables Better Names](https://spin.atomicobject.com/2017/11/01/good-variable-names/)

We recommend you use **snake_case**.

- Base R allows `.` in variable names and functions (such as `read.csv()`), but this goes against best practices for variable naming in many other coding languages. For consistency’s sake, `snake_case` has been adopted across languages, and modern packages and functions typically use it (i.e. `readr::read_csv()`). As a very general rule of thumb, if a package you’re using doesn’t use `snake_case`, there may be an updated version or more modern package that *does*, bringing with it the variety of performance improvements and bug fixes inherent in more mature and modern software.

> **NOTE:**
>
> You may also see `camelCase` throughout the R code you come across. This is *okay* but not ideal – try to stay consistent across all your code with `snake_case`.

> **NOTE:**
>
> Again, it’s also worth noting there’s nothing inherently wrong with using `.` in variable names, just that it goes against style best practices that are cropping up in data science, so it’s worth getting rid of these bad habits now.

See also [Object Naming](../chapters/coding-style.llms.md#sec-object-naming).

## 17 Function calls

Name the arguments in a function call, and put each argument on its own line when the call has two or more named arguments. The [Name Function Arguments](../chapters/coding-style.llms.md#sec-name-arguments) section gives the full rule and its exceptions.

Here’s an example of what not to do when calling the function `calc_fluseas_mean()`:

``` r
mean_Y <- calc_fluseas_mean(flu_data, "maari_yn", FALSE)
```

And here it is again using the best practices we’ve outlined:

``` r
mean_Y <- calc_fluseas_mean(
  data = flu_data,
  yname = "maari_yn",
  silent = FALSE
)
```

## 18 Modular design

[Modular programming](https://en.wikipedia.org/wiki/Modular_programming) splits a program into separate **modules**, each of which does one job and can be understood, tested and changed on its own. In R and Python, a module can be a function, a file or a package. Splitting a problem into such parts is called [decomposition](https://en.wikipedia.org/wiki/Decomposition_(computer_science)). Guides to scientific computing recommend it: Wilson et al. ([2014](#ref-wilson2014best)) advise modularizing code rather than copying and pasting it, and Wilson et al. ([2017](#ref-wilson2017good)) advise decomposing programs into functions.

Each module has an **interface** and an **implementation**. The interface is what other code may rely on: for an R function, its name, arguments and return value; for a package, its exported functions ([Wickham and Bryan 2023](#ref-wickham2023rpkgs)). The implementation is everything else. Code that calls a module depends only on its interface, so the smaller the interface, the more of the module you can change without changing that code.

Two properties describe how well a program is divided ([Stevens et al. 1974](#ref-stevens1974structured)):

- **Cohesion** is how closely the parts inside one module belong together. Aim for high cohesion: a file that cleans one dataset is more cohesive than a `utils.R` file that holds every helper in the project.
- **Coupling** is how strongly one module depends on another, for example on its internal details or on shared global state. Aim for low coupling: a script that calls a function from another file is less coupled than one that `source()`s that file and then uses the intermediate objects it created.

### 18.1 Decide what each module hides

Parnas ([1972](#ref-parnas1972criteria)) described two ways to split the same program into modules. One split followed the steps of the program in order. The other gave each module one design decision that was likely to change, such as a file format or a data structure, and hid that decision behind the module’s interface. Parnas argued that the second split is easier to change, because a change to one of those decisions touches only one module. This approach is called **information hiding**.

In a data analysis, decisions that often change include:

- the format and location of the raw data;
- how a variable is coded or cleaned;
- which model is fitted.

Give each decision its own function or file. For example, suppose that only `read_survey_data()` knows that the survey arrives as a CSV file:

``` r
read_survey_data <- function(path) {
  readr::read_csv(path, show_col_types = FALSE)
}
```

If the survey later moves into a database, you change only `read_survey_data()`, and the code that calls it keeps working:

``` r
raw_data <- read_survey_data(here::here("data", "survey.csv"))
clean_data <- clean_survey_data(raw_data)
model <- fit_coverage_model(clean_data)
```

### 18.2 When to make something a module

A useful test is whether you can state the code’s job in one sentence and name its inputs and outputs. If you can, it is a candidate for its own function. Move a set of functions into a package only once several projects use them, since a package adds documentation, tests and releases to maintain (see [Complete Package Development Workflow](#sec-r-workflow)).

## 19 Function decomposition

Function decomposition improves code readability and maintainability by breaking complex logic into focused, reusable units. When a function becomes too long or handles too many concerns, split it into smaller helper functions with clear responsibilities.

Key goals of decomposition include:

- Breaking a big problem into smaller subproblems that are easier to reason about
- Making code easier to read, review, and test
- Pushing low-level complexity “downward” into helper functions so the main workflow stays clear

## 20 When to decompose a function

Consider decomposition when one or more of these are true:

- A function is doing multiple jobs (validation, transformation, modeling, and formatting)
- Most of the function body is a single `if`-`else`; split the two cases into separate functions so each path has a clear name and contract
- You need comments to explain every few lines just to follow the logic
- You are repeating the same block in multiple places, or you are about to copy and paste a block for the first time. Some people wait until the second or third copy, but by then you have to find every copy, and some may have changed.
- The function is too long to take in at once (see [Section 27](#sec-function-length-limits))
- You want to test one part of a workflow independently of the rest
- The current function is hard to scan because implementation details hide the main idea

## 21 How to decompose in practice

A practical sequence is:

1.  Write down the top-level steps in plain language.
2.  Extract one step at a time into a helper function.
3.  Give each helper a single, specific contract (inputs, outputs, and assumptions).
4.  Keep the orchestration function short, so it reads like a workflow outline.
5.  Add or update tests around each helper and the top-level function.

## 22 Top-down and bottom-up design

The sequence in [How to decompose in practice](#sec-decompose-in-practice) starts from the top: name the top-level steps first, then write a function for each. This is top-down design, also called stepwise refinement, and a step that is still too large can be refined the same way. The opposite is bottom-up design: write and test the small pieces first, then combine them into larger functions until the top-level workflow exists. See [Bottom-up and top-down approaches](https://en.wikipedia.org/wiki/Bottom-up_and_top-down_approaches#Software_development) for more on both approaches, including how top-down design spread in software in the 1970s.

Each approach has a strength and a typical risk:

- Top-down design keeps the overall workflow clear, but the lowest-level functions are written and tested last, so problems in them surface late. Writing a short stub for each step, a placeholder that returns a fixed value, lets the top-level function run and be tested early.
- Bottom-up design gets working, tested pieces quickly, and those pieces are easy to reuse. But the pieces may not fit together, because they were written before the workflow that calls them.

Most software projects combine the two. Sketch the top-level workflow first, so the pieces have a known purpose and interface, and reuse existing functions, from your own code or from packages, wherever one already does a step.

## 23 Decomposing validation blocks

A common case for decomposition is a function that opens with a long sequence of input-validation checks. When the same validation pattern repeats for multiple inputs, extract it into a helper:

``` r
# Before: repeated validation blocks inline
build_analysis_cache <- function(
    rebuild_signal, signal_files, signal_dir,
    rebuild_finance, finance_files, finance_dir,
    ...) {
  if (rebuild_signal && length(signal_files) == 0L) {
    cli::cli_abort(c(
      "Cannot rebuild Signal source data.",
      "x" = "No raw files found in {.path {signal_dir}}.",
      "i" = "Use {.val auto} to reuse an existing RDS."
    ))
  }
  if (rebuild_finance && length(finance_files) == 0L) {
    cli::cli_abort(c(
      "Cannot rebuild finance source data.",
      "x" = "No raw files found in {.path {finance_dir}}.",
      "i" = "Use {.val auto} to reuse an existing RDS."
    ))
  }
  # ... same pattern for mapping, then more for cached-RDS checks ...
}

# After: extract the repeated pattern into a helper
validate_source_rebuild <- function(
    rebuild,
    source_files,
    label,
    search_path,
    call = rlang::caller_env()) {
  if (!rebuild || length(source_files) > 0L) return(invisible(NULL))
  cli::cli_abort(
    c(
      "Cannot rebuild {label} source data.",
      "x" = "No raw {label} files were found in {.path {search_path}}.",
      "i" = "Use {.val auto} to reuse an existing source RDS."
    ),
    call = call
  )
}

build_analysis_cache <- function(
    rebuild_signal, signal_files, signal_dir,
    rebuild_finance, finance_files, finance_dir,
    rebuild_mapping, mapping_files, s_drive_path,
    ...) {
  validate_source_rebuild(rebuild_signal, signal_files, "Signal", signal_dir)
  validate_source_rebuild(rebuild_finance, finance_files, "finance", finance_dir)
  validate_source_rebuild(rebuild_mapping, mapping_files, "mapping", s_drive_path)
  # ... main logic is now immediately visible
}
```

Benefits of this pattern:

- The main function reads as a workflow outline rather than a wall of `if`/`cli_abort` blocks.
- Each validation rule is defined once and tested once.
- Adding a new data source requires one new call, not a copy-pasted block.
- Error message formatting stays consistent across all sources.

Place each extracted helper in its own file ([Section 26](#sec-one-function-per-file)), not above or below the caller in the same file.

## 24 Examples borrowed from package PRs

In [`UCD-SERG/rpt` PR \#100](https://github.com/UCD-SERG/rpt/pull/100), a top-level function was updated to call dedicated helpers, with helper logic split into separate files. The workflow moved from “do everything in one function” toward a clearer sequence of validation, cleaning, calculation, and formatting steps. This made the top-level function easier to read, while isolating validation and formatting details in reusable units.

In [`UCD-SERG/shigella` PR \#11](https://github.com/UCD-SERG/shigella/pull/11), focused analysis functions were added in separate files, moving away from larger script-style helpers toward single-purpose, testable package functions.

## 25 Related references

For background and related ideas, see [Modular design](#sec-modular-design), [Code refactoring](https://en.wikipedia.org/wiki/Code_refactoring), and [Functional decomposition](https://en.wikipedia.org/wiki/Functional_decomposition).

## 26 One function per file

Give each function its own file rather than bundling multiple functions into one file. This applies to exported functions, internal helpers, and test helpers alike — the only exception is a trivial two-line wrapper that is inseparable from its caller.

### 26.1 R packages

Under `R/`, name the file after the function it contains: `simulate_data()` lives in `R/simulate_data.R`. A private helper that is more than a two-liner still gets its own file, named after the helper, even if only one caller uses it.

### 26.2 Why

A file with one function is easier to find, easier to diff (a change to one function does not sit inside an unrelated grep hit for a different one), and matches how `git blame` and code-review tools attribute changes. Bundling unrelated functions into one file — because they were added in the same PR, or because an existing file happened to be open — accumulates unrelated concerns over time.

### 26.3 Adding to an existing multi-function file

When adding a function to a file that already holds others (common in older code that predates this convention), put the **new** function in its own file so at least new code follows the convention going forward. Splitting every pre-existing function out is a separate, larger refactor.

### 26.4 Relationship to function decomposition

When decomposing a large function ([Section 19](#sec-function-decomposition)), place each extracted helper in its own file rather than above or below the caller in the same file. The caller file then contains only the orchestration function, and each helper is independently findable and testable.

## 27 Function length limits

Function length matters because very long functions can hide workflow intent, increase maintenance burden, and make targeted testing harder. The sources below combine community discussions (opinion-based) with a formal complexity reference. Use the community links for examples of practitioner viewpoints, and the complexity reference for a formal metric.

Sources:

- [Reddit (r/learnprogramming)](https://www.reddit.com/r/learnprogramming/comments/47avb5/one_long_function_2001000_lines_of_codes_or_one/): February 2016 community thread asking whether one long function or many smaller functions is preferable.
- [SoloLearn discussion](https://www.sololearn.com/en/Discuss/1278705/optimal-number-of-lines-of-code-of-functions): commenters describe different line-count conventions (including 20-line and 100-line limits) and discuss readability and testability tradeoffs.
- [Stack Overflow: “When is a function too long?”](https://stackoverflow.com/questions/475675/when-is-a-function-too-long) and [Software Engineering Stack Exchange: “What is the ideal length of a method for you?”](https://softwareengineering.stackexchange.com/questions/133404/what-is-the-ideal-length-of-a-method-for-you): older Q&A threads (September 2008 and February 2012, respectively) focused on practical criteria for deciding when to split methods.
- [Cyclomatic complexity](https://en.wikipedia.org/wiki/Cyclomatic_complexity): defines complexity by counting independent execution paths/decision points; this reinforces that branching complexity is often a better risk indicator than raw line count alone.

Synthesizing these viewpoints for research code yields the following practical rules:

1.  Use `<150` lines as a provisional heuristic trigger to reassess decomposition, not a hard constraint.
2.  Prefer single-purpose functions with clear names and contracts.
3.  Watch decision complexity (branching and nesting), not only length.
4.  Decompose when the top-level story is hard to follow or hard to test.

## 28 Keep It Short and Simple (KISS)

The [KISS principle](https://en.wikipedia.org/wiki/KISS_principle) — “Keep It Short and Simple” — says that most systems work best when they are kept simple, so unnecessary complexity should be avoided rather than managed. A blunter phrasing — the one aircraft engineer Kelly Johnson actually coined at the Lockheed Skunk Works — is “keep it simple, stupid”: his standing challenge was that his team’s aircraft must be repairable by an average mechanic in the field with only a handful of common tools.

The principle carries directly into software development: code is read, debugged, and modified far more often than it is written, and it is usually maintained by someone with less context than the original author had — often your own future self.

Rationales for keeping code short and simple:

- **Fewer bugs.** Less code and simpler control flow leave fewer places for defects to hide and make the remaining logic easier to reason about.
- **Easier review.** A reviewer can hold a short, single-purpose function in their head; they cannot do that with a sprawling one.
- **Cheaper maintenance.** Simple code can be modified confidently; complex code makes every change risky and slow.
- **Faster onboarding.** New team members become productive sooner when the codebase does things the plain, expected way.

Simplicity is not an excuse to drop requirements: the goal is the simplest solution that still does the whole job, not a simpler job. The preceding sections on function decomposition and function length limits, and the guidance on [avoiding deep nesting](../chapters/coding-style.llms.md#sec-avoid-nesting), are concrete applications of this principle.

## 29 Defense in Depth

**Defense in depth** is the practice of protecting an important guarantee with several independent layers, so that when one layer fails, another still catches the problem. The name comes from security engineering, where a system is protected by multiple countermeasures rather than a single wall. Reason ([2000](#ref-reason2000human)) described the same idea for accidents in complex systems as the “Swiss cheese” model: each defense has holes, like a slice of Swiss cheese, and an accident happens only when the holes in every layer line up. Adding a layer does not remove the holes in the others; it makes it less likely that a problem passes through all of them.

In research software, the guarantees worth layering include:

- that results can be reproduced from the code and data;
- that code merged to the main branch passes its tests;
- that private data never reaches a public repository.

Each of these can be guarded by several layers:

- **Prevention** before the mistake, such as a type or argument check, or a pre-commit hook.
- **Detection** soon after it, such as a test or a lint check that runs on every push.
- **Review**, in which a person or a separate tool reads the change.
- **Recovery** after it, such as version control, which lets you revert a bad change.

### 29.1 Make the layers independent

Layers protect only if they do not fail for the same reason. Two checks that run the same script, read the same configuration, or depend on the same service fail together, and count as one layer. Prefer layers that differ in mechanism (a test, a linter, a reviewer), in timing (before a commit, in CI, at review), and in who or what operates them.

### 29.2 Test each layer on its own

A layer that fails silently is worse than no layer, because it makes the guarantee look protected when it is not. Test each layer separately from the others: give it an input it must catch, and confirm that it does. For example, to test a linter in CI, push a branch with a deliberate violation and confirm that the check fails. Do this when the check is first added and again whenever it changes, since a configuration error often turns a check into one that always passes.

A check that reports success should also show that it ran. A check that finds nothing because it inspected nothing (an empty file list, a wrong path, a skipped step) looks the same as a check that found nothing wrong. Have each layer fail, or say so loudly, when it has nothing to check, in keeping with the principle of failing fast (see [Assertions and Input Validation](../chapters/coding-style.llms.md#sec-assertions-input-validation)).

### 29.3 Layers have a cost

Each layer costs time to build, maintain and wait for, and several layers guarding a trivial guarantee are over-engineered (see [KISS](#sec-kiss)). Reserve defense in depth for guarantees whose failure is costly or hard to notice, such as a wrong result in a published analysis.

The [Preventing Repeated Mistakes](../chapters/repeated-mistakes.llms.md) page covers what to ask about a defense besides its depth.

## 30 Decomposing Code Chunks in Quarto Documents

A Quarto document should read as narrative plus orchestration: each code chunk calls documented functions and displays their results, and the surrounding prose carries the analysis story. Complex logic belongs in named functions, not inline in chunks.

When a chunk grows into substantial logic — a multi-step data manipulation, a function defined inline, a non-trivial transformation, or the same block copied across chunks — extract that logic into a function and have the chunk call it. Following the function-decomposition ([Section 19](#sec-function-decomposition)), one-function-per-file ([Section 26](#sec-one-function-per-file)), and length-limit ([Section 27](#sec-function-length-limits)) principles, give the function its own file under `R/`, with full [`{roxygen2}`](https://roxygen2.r-lib.org/) documentation, the same way any other package function is written. The chunk then shrinks to a call plus whatever narrative or display wraps it.

Why this matters: a function can be unit-tested, reused across chunks and analyses, and documented; inline chunk code can be none of these. Keeping logic inline also buries the analysis narrative under implementation detail, and duplicates code that should have one home.

The UCD-SERG shared linter set enforces the function-definition half of this rule: `lms::function_location_linter()` (part of `lms::default_linters()`) flags a named function defined at the top level of any file outside the designated directories (`R/` and `tests/` by default), including inside a `.qmd` chunk. Loose chunk logic that was never wrapped in a function at all is not something a linter can catch, so watch for it when writing and reviewing analyses: a chunk carrying substantial inline logic is a decomposition finding, and the fix is to move the logic into `R/` and leave the chunk calling it.

## 31 The here package

The `here` package is one great R package that helps multiple collaborators deal with the mess that is working directories within an R project structure. Let’s say we have an R project at the path `/home/oski/Some-R-Project`. My collaborator might clone the repository and work with it at some other path, such as `/home/bear/R-Code/Some-R-Project`. Dealing with working directories and paths explicitly can be a very large pain, and as you might imagine, setting up a Config with paths requires those paths to flexibly work for all contributors to a project. This is where the `here` package comes in, and [here is a great vignette describing it](https://here.r-lib.org/articles/here.html).

*See also [The here Package](../chapters/coding-style.llms.md#sec-here-package-style) for code style guidelines on using the here package.*

## 32 Integrating Box and Dropbox

Box and Dropbox are cloud-based file sharing systems that are useful when dealing with large files. When scripts generate large output files, the files can slow down the workflow if they are pushed to GitHub. If nobody pushes them, collaboration is difficult, since not everyone has a copy of each file, unless we duplicate files and share them manually. The files might also take up a lot of local storage. Box and Dropbox help us avoid these issues by automatically storing the files, reading data, and writing data back to the cloud.

Box and Dropbox are separate platforms, but we can use either one to store and share files. To use them, we can install the packages that have been created to integrate Box and Dropbox into R. The set-up instructions are detailed below.

Make sure to authenticate before reading and writing from either Box or Dropbox. The authentication commands should go in the configuration file; it only needs to be done once. This will prompt you to give your login credentials for Box and Dropbox and will allow your application to access your shared folders.

### 32.1 Box

Follow the instructions in this section to use the `boxr` package. Note that there are a few setup steps that need to be done on the box website before you can use the `boxr` package, [explained here](https://r-box.github.io/boxr/articles/boxr-app-interactive.html#create) in the section “Creating an Interactive App.” This gets the authentication keys that must be put in box. Once that is done, add the authentication keys to your code in the configuration file, with `box_auth(client_id = "<your_client_id>", client_secret = "<your_client_secret_id>")`. It is also important to set the default working directory so that the code can reference the correct folder in box: `box_setwd(<folder_id>)`. The folder ID is the sequence of digits at the end of the URL.

Further details can be found [here](https://github.com/r-box/boxr).

### 32.2 Dropbox

Follow the instructions at [this link](https://github.com/karthik/rdrop2) to use the `rdrop2` package. Similar to the `boxr` package, you must authenticate before reading and writing from Dropbox, which can be done by adding `drop_auth()` to the configuration file.

Saving the authentication token is not required, although it may be useful if you plan on using Dropbox frequently. To do so, save the token with the following commands. Tokens are valid until they are manually revoked.

    # first time only
    # save the output of drop_auth to an RDS file
    token <- drop_auth()
    # this token only has to be generated once, it is valid until revoked
    saveRDS(token, "/path/to/tokenfile.RDS")

    # all future usages
    # to use a stored token, provide the rdstoken argument
    drop_auth(rdstoken = "/path/to/tokenfile.RDS")

## 33 r-lib Packages

The [r-lib](https://github.com/r-lib) GitHub organization, maintained primarily by the Posit team, hosts a collection of foundational R packages for package development, infrastructure, and general programming. These packages underpin much of the modern R ecosystem.

## 34 Package Development

### 34.1 [`{usethis}`](https://usethis.r-lib.org/)

[`{usethis}`](https://usethis.r-lib.org/) automates repetitive tasks that arise during project setup and development, both for R packages and non-package projects. It provides functions for setting up testing, CI, licenses, Git, and GitHub integrations, making it the go-to companion for `devtools`.

### 34.2 [`{devtools}`](https://devtools.r-lib.org/)

[`{devtools}`](https://devtools.r-lib.org/) provides a suite of tools for the R package development workflow. It wraps many lower-level tools such as `pkgbuild`, `pkgload`, and `rcmdcheck` behind a convenient interface. Key functions include `load_all()`, `document()`, `test()`, `check()`, and `install()`.

### 34.3 [`{roxygen2}`](https://roxygen2.r-lib.org/)

[`{roxygen2}`](https://roxygen2.r-lib.org/) lets you write documentation in-source, alongside the code it documents, using `#'` comment blocks. It generates `.Rd` files for the `man/` directory and updates `NAMESPACE`. It is the standard approach to R package documentation.

### 34.4 [`{pkgdown}`](https://pkgdown.r-lib.org/)

[`{pkgdown}`](https://pkgdown.r-lib.org/) builds a documentation website for an R package from its source. It converts `README`, vignettes, and function documentation into a navigable website, and integrates with GitHub Actions for automatic deployment.

### 34.5 [`{pkgload}`](https://pkgload.r-lib.org/)

[`{pkgload}`](https://pkgload.r-lib.org/) simulates the process of installing and loading a package, enabling rapid interactive development. It is the backend for `devtools::load_all()`.

### 34.6 [`{pkgbuild}`](https://pkgbuild.r-lib.org/)

[`{pkgbuild}`](https://pkgbuild.r-lib.org/) provides tools for building R packages, finding compilers, and checking whether a build environment (such as Rtools on Windows) is available.

### 34.7 [`{rcmdcheck}`](https://rcmdcheck.r-lib.org/)

[`{rcmdcheck}`](https://rcmdcheck.r-lib.org/) runs `R CMD check` from within R and captures the results in a structured format. It is used by CI systems and `devtools::check()`.

### 34.8 [`{remotes}`](https://remotes.r-lib.org/)

[`{remotes}`](https://remotes.r-lib.org/) installs R packages from remote sources including GitHub, GitLab, Bitbucket, URLs, and local files. It is a lightweight alternative to `devtools::install_github()`.

### 34.9 [`{pak}`](https://pak.r-lib.org/)

[`{pak}`](https://pak.r-lib.org/) installs R packages from CRAN, GitHub, and other sources, with fast parallel downloads and automatic system-dependency handling. It is r-lib’s modern alternative to `install.packages()` and `remotes` for interactive use.

### 34.10 [`{revdepcheck}`](https://revdepcheck.r-lib.org/)

[`{revdepcheck}`](https://revdepcheck.r-lib.org/) automates reverse dependency checking — checking that changes to a package do not break packages that depend on it. It is used by package maintainers before CRAN releases.

### 34.11 [`{desc}`](https://desc.r-lib.org/)

[`{desc}`](https://desc.r-lib.org/) provides tools for reading, writing, and manipulating `DESCRIPTION` files. It is used internally by `usethis` and other developer-facing tools.

### 34.12 [`{pkgcache}`](https://r-lib.github.io/pkgcache/)

[`{pkgcache}`](https://r-lib.github.io/pkgcache/) provides a local cache of CRAN-like metadata and package files, speeding up package installation. It is used internally by `pak`.

### 34.13 [`{lifecycle}`](https://lifecycle.r-lib.org/)

[`{lifecycle}`](https://lifecycle.r-lib.org/) manages the life cycle of functions and arguments, providing the experimental/superseded/deprecated badges and deprecation warnings used across the tidyverse and r-lib ecosystems.

## 35 Testing and Quality

### 35.1 [`{testthat}`](https://testthat.r-lib.org/)

[`{testthat}`](https://testthat.r-lib.org/) is the most widely used R testing framework. It provides a readable, expressive way to write unit tests for R packages, with functions like `expect_equal()`, `expect_error()`, and `expect_snapshot()`.

### 35.2 [`{covr}`](https://covr.r-lib.org/)

[`{covr}`](https://covr.r-lib.org/) measures and reports test coverage for R packages. It can generate HTML reports, submit results to Codecov, and is commonly integrated into CI pipelines.

### 35.3 [`{waldo}`](https://waldo.r-lib.org/)

[`{waldo}`](https://waldo.r-lib.org/) finds and describes differences between R objects. It provides clearer, more informative output than `identical()` or `all.equal()`, and is used internally by `testthat` to display test failures.

### 35.4 [`{lintr}`](https://lintr.r-lib.org/)

[`{lintr}`](https://lintr.r-lib.org/) performs static code analysis (linting) for R. It checks for style issues, potential errors, and common anti-patterns, and integrates with RStudio, VS Code, and CI pipelines.

## 36 Core Language and Infrastructure

### 36.1 [`{rlang}`](https://rlang.r-lib.org/)

[`{rlang}`](https://rlang.r-lib.org/) provides a low-level API for working with R’s core language features, including environments, quosures, symbols, and non-standard evaluation (tidy eval). It is a foundational dependency for tidyverse packages and tidy eval programming.

### 36.2 [`{vctrs}`](https://vctrs.r-lib.org/)

[`{vctrs}`](https://vctrs.r-lib.org/) defines a principled type system for R vectors, providing tools for coercion, casting, and size-stability. It underpins the consistent behavior of `dplyr` and `tidyr` across vector types.

### 36.3 [`{withr}`](https://withr.r-lib.org/)

[`{withr}`](https://withr.r-lib.org/) allows code to be run with temporarily modified global state — changing options, environment variables, working directories, or random seeds — and reliably restoring them afterward. Essential for writing side-effect-free tests.

### 36.4 [`{cli}`](https://cli.r-lib.org/)

[`{cli}`](https://cli.r-lib.org/) provides a rich toolkit for building command-line interfaces in R. It supports color, ANSI styling, progress bars, spinners, and formatted messages. It is the modern replacement for `crayon` and is used throughout the tidyverse.

### 36.5 [`{R6}`](https://r6.r-lib.org/)

[`{R6}`](https://r6.r-lib.org/) implements encapsulated, reference-based object-oriented programming in R. Unlike S3 or S4, R6 classes support mutable state and inheritance in a style familiar from Python or Java.

### 36.6 [`{cpp11}`](https://cpp11.r-lib.org/)

[`{cpp11}`](https://cpp11.r-lib.org/) provides a modern C++11 interface for interacting with R’s C API. It is a lightweight, header-only alternative to `Rcpp`, designed to simplify writing and debugging C++ extensions for R.

## 37 System and Process

### 37.1 [`{fs}`](https://fs.r-lib.org/)

[`{fs}`](https://fs.r-lib.org/) provides a cross-platform, uniform interface to file system operations. It replaces inconsistent base R file functions with a tidy API using `path_*()`, `file_*()`, `dir_*()`, and `link_*()` functions that always return character vectors.

### 37.2 [`{processx}`](https://processx.r-lib.org/)

[`{processx}`](https://processx.r-lib.org/) runs external system processes asynchronously or synchronously from R, with full control over stdin, stdout, and stderr. It is the backend for `callr`, and is used internally by `rcmdcheck`.

### 37.3 [`{callr}`](https://callr.r-lib.org/)

[`{callr}`](https://callr.r-lib.org/) calls R functions in separate R processes. This is useful for running code in a clean environment, isolating side effects, or parallelizing work. It builds on top of `processx`.

### 37.4 [`{ps}`](https://ps.r-lib.org/)

[`{ps}`](https://ps.r-lib.org/) provides a cross-platform API for listing, querying, and manipulating system processes from R. It is used internally by `processx` and `callr`.

## 38 HTTP and Web

### 38.1 [`{httr2}`](https://httr2.r-lib.org/)

[`{httr2}`](https://httr2.r-lib.org/) is a modern, pipe-friendly HTTP client for R. It replaces `httr` with a cleaner API, better support for OAuth, rate limiting, retries, and request/response bodies. Preferred for new code.

### 38.2 [`{httr}`](https://httr.r-lib.org/)

[`{httr}`](https://httr.r-lib.org/) is a widely-used HTTP client for R, providing wrappers for `GET()`, `POST()`, `PUT()`, `DELETE()`, and other HTTP verbs, as well as OAuth support. It has been superseded by `httr2` for new development.

### 38.3 [`{gh}`](https://gh.r-lib.org/)

[`{gh}`](https://gh.r-lib.org/) provides a minimal client for the GitHub REST API. It handles authentication and pagination, and is used internally by `usethis` for GitHub operations.

### 38.4 [`{gargle}`](https://gargle.r-lib.org/)

[`{gargle}`](https://gargle.r-lib.org/) provides authentication utilities for Google APIs, including OAuth 2.0, service accounts, and Application Default Credentials. It is used by `googledrive`, `googlesheets4`, and other Google-backed R packages.

## 39 Utilities

### 39.1 [`{here}`](https://here.r-lib.org/)

[`{here}`](https://here.r-lib.org/) builds file paths relative to the project root, so scripts work regardless of the current working directory. We recommend `{here}` for file paths (see [Section 31](#sec-here-package-practices)).

### 39.2 [`{memoise}`](https://memoise.r-lib.org/)

[`{memoise}`](https://memoise.r-lib.org/) adds memoisation (function-call caching) to R functions. Wrapping an expensive, pure function with `memoise::memoise()` causes it to cache computed return values in memory or on disk, so repeated calls with identical arguments return instantly from cache instead of recomputing. It supports multiple storage backends via the `cache` argument (such as `cachem::cache_mem()` for in-memory caching and `cachem::cache_disk()` for persistent disk caching across sessions), and provides `memoise::forget()` to clear caches, `memoise::is.memoised()` to test whether a function is memoised, and `memoise::has_cache()` to check whether specific arguments have cached results. Use `{memoise}` only for deterministic functions without side effects (such as pure mathematical evaluations, stable API queries, or idempotent data processing pipelines). Never memoise stochastic simulation routines or functions that generate pseudorandom numbers; memoisation suppresses stochastic variation across repeated calls, silently collapsing random variability by returning stale cached draws.

### 39.3 [`{scales}`](https://scales.r-lib.org/)

[`{scales}`](https://scales.r-lib.org/) converts data values into perceptual properties and formats labels for dates, currencies, and percentages; it powers the scale system of [`{ggplot2}`](https://ggplot2.tidyverse.org/).

### 39.4 [`{sessioninfo}`](https://sessioninfo.r-lib.org/)

[`{sessioninfo}`](https://sessioninfo.r-lib.org/) collects and prints detailed information about the current R session, including package versions and sources. It is a more informative replacement for base R’s `sessionInfo()`.

### 39.5 [`{downlit}`](https://downlit.r-lib.org/)

[`{downlit}`](https://downlit.r-lib.org/) provides syntax highlighting for R code and automatically links function names to their documentation. It is used by `pkgdown` and Quarto for rendering R code in documentation websites.

### 39.6 [`{prettyunits}`](https://r-lib.github.io/prettyunits/)

[`{prettyunits}`](https://r-lib.github.io/prettyunits/) formats quantities such as file sizes, time durations, and byte counts in human-readable form. It is used internally by `devtools`, `remotes`, and progress-reporting packages.

### 39.7 [`{lobstr}`](https://lobstr.r-lib.org/)

[`{lobstr}`](https://lobstr.r-lib.org/) provides tools for visualizing R data structures, including shared-reference trees (`ref()`), abstract syntax trees (`ast()`), and object sizes (`obj_size()`). It is a useful learning and debugging tool.

### 39.8 [`{crayon}`](https://r-lib.github.io/crayon/)

[`{crayon}`](https://r-lib.github.io/crayon/) adds color and formatting to terminal output in R using ANSI codes. It has been largely superseded by `cli` but remains widely used in older code and packages.

### 39.9 [`{styler}`](https://styler.r-lib.org/)

[`{styler}`](https://styler.r-lib.org/) formats R code according to the tidyverse style guide. It provides an RStudio add-in and functions for styling individual files, packages, or projects. See [Section 13](#sec-auto-styling) for more details.

### 39.10 [`{rex}`](https://rex.r-lib.org/)

[`{rex}`](https://rex.r-lib.org/) provides a human-readable interface for constructing regular expressions in R without having to write complex, unreadable regex strings manually. It allows regular expressions to be composed modularly using functions such as `rex()`, `character_class()`, `capture()`, and `some_of()`.

When using `{rex}` inside another R package:

- Add `rex` to `Imports` in the package `DESCRIPTION`.
- Call `rex::register_shortcuts(pkgname)` in `.onLoad()` to prevent `R CMD check` NOTEs regarding undefined global variables when using `rex` shortcuts in package code.
- Call `rex::rex(...)` to compile expressions into regular expression strings for use with functions like `grepl()`, `gsub()`, or [`{stringr}`](https://stringr.tidyverse.org/) functions.

## 40 GitHub Actions

### 40.1 [actions](https://github.com/r-lib/actions)

The [`r-lib/actions`](https://github.com/r-lib/actions) repository provides reusable GitHub Actions workflows for R package development. Commonly used actions include:

- `r-lib/actions/setup-r` — installs R
- `r-lib/actions/setup-renv` — restores an `renv` environment
- `r-lib/actions/check-r-package` — runs `R CMD check`
- `r-lib/actions/setup-r-dependencies` — installs package dependencies

These actions are widely used across R packages hosted on GitHub.

## 41 Tidyverse

Throughout this document there have been references to the Tidyverse, but this section is to explicitly show you how to transform your Base R tendencies to Tidyverse (or Data.Table, Tidyverse’s performance-optimized competitor). Unless your dataset is very large, we recommend that you code in Tidyverse rather than Base R. Tidyverse is quickly becoming [the gold standard](https://rviews.rstudio.com/2017/06/08/what-is-the-tidyverse/) in R data analysis and modern data science packages and code should use Tidyverse style and packages unless there’s a significant reason not to (i.e. big data pipelines that would benefit from Data.Table’s performance optimizations). Note that [`{dtplyr}`](https://dtplyr.tidyverse.org/) provides a data.table backend for dplyr, enabling you to use most of dplyr’s tidy syntax with data.table’s performance optimizations.

The package author has published R for Data Science ([Wickham et al. 2023](#ref-wickham2023r4ds)), which leans heavily on many Tidyverse packages and may be worth checking out.

## 42 Core Tidyverse Packages

The [tidyverse](https://www.tidyverse.org/) is a collection of R packages designed for data science that share an underlying design philosophy, grammar, and data structures. As of tidyverse 1.3.0, the following nine packages are included in the core tidyverse and are loaded automatically when you run `library(tidyverse)`:

### 42.1 [ggplot2](https://ggplot2.tidyverse.org/)

[`{ggplot2}`](https://ggplot2.tidyverse.org/) is a system for declaratively creating graphics, based on The Grammar of Graphics. You provide the data, tell ggplot2 how to map variables to aesthetics and what graphical primitives to use, and it takes care of the details.

### 42.2 [dplyr](https://dplyr.tidyverse.org/)

[`{dplyr}`](https://dplyr.tidyverse.org/) provides a grammar of data manipulation, providing a consistent set of verbs that solve the most common data manipulation challenges. Key functions include `filter()`, `select()`, `mutate()`, `summarize()`, and `arrange()`.

### 42.3 [tidyr](https://tidyr.tidyverse.org/)

[`{tidyr}`](https://tidyr.tidyverse.org/) provides a set of functions that help you get to tidy data. Tidy data is data with a consistent form: in brief, every variable goes in a column, and every column is a variable. Key functions include `pivot_longer()`, `pivot_wider()`, `separate()`, and `unite()`.

#### When to use dplyr vs tidyr

While both [`{dplyr}`](https://dplyr.tidyverse.org/) and [`{tidyr}`](https://tidyr.tidyverse.org/) work with data frames, they serve different purposes:

- **Use dplyr** for data manipulation within the current structure: filtering rows, selecting columns, creating new variables, summarizing data, or joining datasets. These operations work with your data as-is.

- **Use tidyr** for reshaping your data structure itself: converting between wide and long formats (`pivot_longer()`, `pivot_wider()`), splitting or combining columns (`separate()`, `unite()`), or handling missing values explicitly (`complete()`, `fill()`).

These packages work together seamlessly in data analysis workflows. A typical pattern is to use tidyr to reshape your data into the right structure, then use dplyr to manipulate and analyze it.

### 42.4 [readr](https://readr.tidyverse.org/)

[`{readr}`](https://readr.tidyverse.org/) provides a fast and friendly way to read rectangular data (like csv, tsv, and fwf). It is designed to flexibly parse many types of data found in the wild, while still cleanly failing when data unexpectedly changes.

### 42.5 [purrr](https://purrr.tidyverse.org/)

[`{purrr}`](https://purrr.tidyverse.org/) enhances R’s [functional programming](https://en.wikipedia.org/wiki/Functional_programming) (FP) toolkit by providing a complete and consistent set of tools for working with functions and vectors. Once you master the basic concepts, purrr allows you to replace many for loops with code that is easier to write and more expressive. See [Section 9](#sec-iteration) for more details on using purrr.

### 42.6 [tibble](https://tibble.tidyverse.org/)

[`{tibble}`](https://tibble.tidyverse.org/) is a modern re-imagining of the data frame, keeping what time has proven to be effective, and throwing out what it has not. Tibbles are data.frames that are lazy and surly: they do less and complain more forcing you to confront problems earlier, typically leading to cleaner, more expressive code.

### 42.7 [stringr](https://stringr.tidyverse.org/)

[`{stringr}`](https://stringr.tidyverse.org/) provides a cohesive set of functions designed to make working with strings as easy as possible. It is built on top of stringi, which uses the ICU C library to provide fast, correct implementations of common string manipulations.

### 42.8 [forcats](https://forcats.tidyverse.org/)

[`{forcats}`](https://forcats.tidyverse.org/) provides a suite of useful tools that solve common problems with factors. R uses factors to handle categorical variables, variables that have a fixed and known set of possible values.

### 42.9 [lubridate](https://lubridate.tidyverse.org/)

[`{lubridate}`](https://lubridate.tidyverse.org/) provides a set of functions for working with date-times, extending and improving on R’s existing support for them. Key functions include `ymd()`, `mdy()`, `dmy()` for parsing dates, and `year()`, `month()`, `day()` for extracting components.

State the units whenever you subtract two times. R picks the units of the result from its size, so the same line of code can return minutes for one pair of times and hours for another:

``` r
start <- ymd_hms("2024-01-01 08:00:00")
ymd_hms("2024-01-01 08:45:00") - start # 45 mins
ymd_hms("2024-01-01 14:00:00") - start # 6 hours

# Choose the units with difftime()
end <- ymd_hms("2024-01-01 14:00:00")
elapsed <- difftime(end, start, units = "hours")

# Change the units later
units(elapsed) <- "mins" # 360 mins

# as.numeric() drops the units, so name them there too
as.numeric(elapsed, units = "hours") # 6
```

`difftime()` has no months or years, because their lengths vary.

To compute an age or another length in years, use [`time_length()`](https://lubridate.tidyverse.org/reference/time_length.html) on an interval, which follows the calendar. Do not use it on a difference between two dates. A difference is a number of days, and `time_length()` divides that number by 365.25, so a child can appear to be a year too young on a birthday once you round the age down:

``` r
birth_date <- ymd("2018-03-15")
visit_date <- ymd("2019-03-15")
time_length(interval(birth_date, visit_date), "years") # 1
time_length(visit_date - birth_date, "years") # 0.9993
```

## 43 Base R to Tidyverse Translation

[Table 4](#tbl-base-to-tidyverse) is not exhaustive, but is a compact overview to begin to translate Base R into something better:

| Base R | Better Style, Performance, and Utility |
|----|----|
| \_ | \_ |
| `read.csv()` | `readr::read_csv()` or `data.table::fread()` |
| `write.csv()` | `readr::write_csv()` or `data.table::fwrite()` |
| `readRDS` | `readr::read_rds()` |
| `saveRDS()` | `readr::write_rds()` |
| \_ | \_ |
| `data.frame()` | `tibble::tibble()` or `tibble::tribble()` |
| `rbind()` | `dplyr::bind_rows()` |
| `cbind()` | `dplyr::bind_cols()` |
| `df$some_column` | `df |> dplyr::pull(some_column)` |
| `df$some_column = ...` | `df |> dplyr::mutate(some_column = ...)` |
| `df[get_rows_condition,]` | `df |> dplyr::filter(get_rows_condition)` |
| `df[,c(col1, col2)]` | `df |> dplyr::select(col1, col2)` |
| `merge(df1, df2, by = ..., all.x = ..., all.y = ...)` | `df1 |> dplyr::left_join(df2, by = ...)` or `dplyr::full_join` or `dplyr::inner_join` or `dplyr::right_join` |
| \_ | \_ |
| `str()` | `dplyr::glimpse()` |
| `grep(pattern, x)` | `stringr::str_which(string, pattern)` |
| `gsub(pattern, replacement, x)` | `stringr::str_replace_all(string, pattern, replacement)` |
| `ifelse(test_expression, yes, no)` | `if_else(condition, true, false)` |
| Nested: `ifelse(test_expression1, yes1, ifelse(test_expression2, yes2, ifelse(test_expression3, yes3, no)))` | `case_when(test_expression1 ~ yes1, test_expression2 ~ yes2, test_expression3 ~ yes3, TRUE ~ no)` |
| `proc.time()` | `tictoc::tic()` and `tictoc::toc()` |
| `match.arg()` | `rlang::arg_match()` |
| `stopifnot()` | `assertthat::assert_that()` or `assertthat::see_if()` or `assertthat::validate_that()` |
| \_ | \_ |
| `sessionInfo()` | `sessioninfo::session_info()` |

Table 4: Base R functions and their Tidyverse or other replacements

For a more extensive set of syntactical translations to Tidyverse, you can check out [this document](https://tavareshugo.github.io/data_carpentry_extras/base-r_tidyverse_equivalents/base-r_tidyverse_equivalents.html).

## 44 Programming with Tidyverse

Working with Tidyverse within functions can be somewhat of a pain due to non-standard evaluation (NSE) semantics. If you’re an avid function writer, we’d recommend checking out the following resources:

- [Programming with dplyr](https://dplyr.tidyverse.org/articles/programming.html) (package vignette)
- [Using dplyr in packages](https://dplyr.tidyverse.org/articles/in-packages.html) (package vignette)
- [Tidy Eval in 5 Minutes](https://www.youtube.com/watch?v=nERXS3ssntw) (video)
- [Data masking](https://rlang.r-lib.org/reference/topic-data-mask.html) (rlang documentation)
- [Evaluation](https://adv-r.hadley.nz/evaluation.html) (advanced details)
- [Data Frame Columns as Arguments to Dplyr Functions](https://www.brodrigues.co/blog/2016-07-18-data-frame-columns-as-arguments-to-dplyr-functions/) (blog)
- [Standard Evaluation for \*\_join](https://stackoverflow.com/questions/28125816/r-standard-evaluation-for-join-dplyr) (stackoverflow)

See also [Tidyverse Replacements](../chapters/coding-style.llms.md#sec-tidyverse-replacements)

## 45 A Skeptical View

Not everyone agrees that the Tidyverse should come first. In [*Tidyverse Skeptic*](https://matloff.github.io/TidyverseSkeptic/Skeptic.html) ([2019](#ref-matloff-tidyverse-skeptic), source on [GitHub](https://github.com/matloff/TidyverseSkeptic)), Norm Matloff argues that teaching R to noncoders through the Tidyverse is counterproductive. The essay is about teaching beginners, not about teaching computer science students or about whether R is a good tool for experienced coders (which Matloff calls a matter of personal taste). Its main points:

- **Keep it simple.** Base R (vectors, `$`, brackets, loops, `if`/`else`) is less abstract than the Tidyverse, so beginners reach useful analyses sooner.
- **Functional programming is hard for beginners.** Replacing loops with `{purrr}`-style function calls asks novices to master functions, which Matloff sees as the hardest part of R for them.
- **Pipes hinder debugging.** Code written as separate statements can be run and checked one line at a time, but a pipe is harder to step through, and beginners are the ones who make the most mistakes.
- **Narrow coverage looks like success.** Courses built around a few `{dplyr}` verbs leave students unable to use the many CRAN packages that expect base R idioms such as `$`, subscripting, and `summary()`.
- **Teach a mix.** Start with base R, then cover the Tidyverse (because it is popular) and `{data.table}` (because it is fast), so learners can choose the most convenient tool for each task.

Matloff also notes that `{ggplot2}` predates the Tidyverse, and while he praises Posit’s overall contribution to R, he raises concerns about one company steering an open-source ecosystem.

Our recommendation above still stands for day-to-day project code, but the essay is a useful counterweight: learn enough base R to read other people’s code, debug your own, and use the many packages that are not built around the Tidyverse.

The [tinyverse](https://www.tinyverse.org/) site makes a related argument about packages in general: each package you depend on can change and break your project, so add one only when it is worth the risk.

## 46 Coding with R and Python

If you’re using both R and Python, you may wish to check out the [Feather package](https://cran.r-project.org/package=feather) for exchanging data between the two languages [extremely quickly](https://blog.rstudio.com/2016/03/29/feather/).

## 47 Repeating analyses with different variations

In many cases, we will need to apply our modeling on different combinations of interests (outcomes, exposures, etc.). We can certainly use a `for` loop to repeat the execution of a wrapper function, but generally, `for` loops request high memory usage and produce the results in long computation time.

Fortunately, R has some functions which implement looping in a compact form to help repeating your analyses with different variations (subgroups, outcomes, covariate sets, etc.) with better performances.

### 47.1 `lapply()` and `sapply()`

`lapply()` is a function in the base R package that applies a function to each element of a list and returns a list. It’s typically faster than `for`. Here is a simple generic example:

``` r
result <- lapply(
  X = mylist,
  FUN = func
)
```

There is another very similar function called `sapply()`. It also takes a list as its input, but if the output of the `func` is of the same length for each element in the input list, then `sapply()` will simplify the output to the simplest data structure possible, which will usually be a vector.

### 47.2 `mapply()` and `pmap()`

Sometimes, we’d like to employ a wrapper function that takes arguments from multiple different lists/vectors. Then, we can consider using `mapply()` from the base R package or `pmap()` from the `purrr` package.

Please see the simple specific example below where the two input lists are of the same length and we are doing a pairwise calculation:

``` r
mylist1 = list(0:3)
mylist2 = list(6:9)
mylists = list(mylist1, mylist2)

square_sum <- function(x, y) {
  x^2 + y^2
}

#Use `mapply()`
result1 <- mapply(FUN = square_sum, mylist1, mylist2)

#Use `pmap()`
library(purrr)
result2 <- pmap(
  .l = mylists,
  .f = square_sum
)

#unlist(as.list(result1)) = result2 = [36 50 68 90]
```

There are two major differences between `mapply()` and `pmap()`. The first difference is that `mapply()` takes separate lists as its input arguments, while `pmap()` takes a list of lists. Secondly, `mapply()` simplifies its output to a vector, matrix, or array when it can (`SIMPLIFY = TRUE` is the default) and otherwise returns a list, but `pmap()` always returns a list.

However, when **the input lists, or the vectors inside them, are of different lengths AND/OR the wrapper function doesn’t take arguments in pairs, `mapply()` and `pmap()` may not give the preferable results.**

`mapply()` recycles shorter inputs to the length of the longest input, while `pmap()` recycles only inputs of length 1 and requires all other inputs to have the same length. In the example above, `mylist1` and `mylist2` each hold a single element (a vector), so both functions make a single call, `square_sum(0:3, 6:9)`. Assume that now `mylist2 = list(6:12)`. Then, `pmap(mylists, square_sum)` calls `square_sum(0:3, 6:12)`, and R’s vector arithmetic inside `square_sum()` recycles `0:3`, generating `[36 50 68 90 100 122 148]` where elements 0, 1, and 2 are recycled to match 10, 11, and 12. R also gives the warning “longer object length is not a multiple of shorter object length.”

Thus, unless the recycling pattern described above is a desirable feature for a certain experiment design, **when the input lists, or the vectors inside them, are of different lengths, the best practice is probably to use `lapply()` and then combine the results.**

Here is an example where we’d like to find the `square_sum` for every element combination of `mylist1` and `mylist2`.

``` r
mylist1 <- list(0:3)
mylist2 <- list(6:12)

square_sum <- function(x, y) {
  x^2 + y^2
}

results <- list()

for (i in seq_along(mylist1[[1]])) {
  result <- lapply(
    X = mylist2,
    FUN = function(y) square_sum(mylist1[[1]][i], y)
  )
  results[[i]] <- result
}
```

This example doesn’t work in the way that 0 is paired to 6, 1 is paired to 7, and so on. Instead, every element in `mylist1` will be paired with every element in `mylist2`. Thus, the “unlisted” results from the example will have $4*7 = 28$ elements.

We can use `flatten()` or `unlist()` functions to decrease the depths of our results. If the results are data frames, then we will need to use `bind_rows()` to combine them.

### 47.3 Parallel processing with `parallel` and `future` packages

One big drawback of `lapply()` is its long computation time, especially when the list length is long. Fortunately, computers nowadays must have multiple cores which makes parallel processing possible to help make computation much faster.

Assume you have a list called `mylist` of length 1000, and `lapply(X = mylist, FUN = func)` applies the function to each of the 1000 elements one by one in $T$ seconds. If we could execute the `func` in $n$ processors simultaneously, then ideally, we would shrink the computation time to $T/n$ seconds.

In practice, using functions under the `parallel` and the `future` packages, we can split `mylist` into smaller chunks and apply the function to each element of the several chunks in parallel in different cores to significantly reduce the run time.

#### `parLapply()`

Below is a generic example of `parLapply()`:

``` r
library(parallel)

# Set how many processors will be used to process the list and make cluster
n_cores <- 4
cl <- makeCluster(n_cores)

#Use parLapply() to apply func to each element in mylist
result <- parLapply(
  cl = cl,
  X = mylist,
  fun = func
)

#Stop the parallel processing
stopCluster(cl)
```

Let’s still assume `mylist` is of length 1000. The `parLapply` above splits `mylist` into 4 sub-lists each of length 250 and applies the function to the elements of each sub-list in parallel. To be more specific, first apply the function to element 1, 251, 501, 751; second apply to element 2, 252, 502, 752; so on and so forth. As such, the computation time will be greatly reduced.

You can use `parallel::detectCores()` to test how many cores your machine has and to help decide what to put for `n_cores`. It would be a good idea to leave at least one core free for the operating system to use.

We will always start `parLapply()` with `makeCluster()`. **`stopCluster()` is not fully necessary but follows the best practices.** If not stopped, the processing will continue in the back end and consuming the computation capacity for other software in your machine. But keep in mind that stopping the cluster is similar quitting R, meaning that you will need to re-load the packages needed when you need to do parallel processing use `parLapply()` again.

#### `future_lapply()`

Below is a generic example of `future_lapply()`:

``` r
library(future)
library(future.apply)

# First, plan how the future_lapply() will be resolved
future::plan(
  multisession, workers = future::availableCores() - 1
)

# Use future_lapply() to apply func to each element in mylist
future_lapply(
  X = mylist,
  FUN = func
)
```

Here, `future::availableCores()` checks how many cores your machine has. Similar to `parLapply()` showed above, `future_lapply()` parallelizes the computation of `lapply()` by executing the function `func` simultaneously on different sub-lists of `mylist`.

## 48 Reviewing Code

Peer code review is a collaborative practice that improves scientific rigor, fosters shared understanding, and catches bugs before analysis results are shared or published. The recommended pull request workflow, author and reviewer expectations, and response protocol are consolidated in [Collaborative Software Development](../chapters/collaborative-software-development.llms.md#sec-collab-dev).

### 48.1 Why We Review Code

Code review serves several vital purposes:

- **Error prevention**: Catching data processing and analytical bugs early, before findings enter manuscripts or reports.
- **Reproducibility**: Verifying that scripts execute cleanly from scratch without undocumented manual interventions or environment-specific dependencies.
- **Knowledge transfer**: Sharing analytical methods, R idioms, and package features across the team.
- **Maintainability**: Ensuring that analysis pipelines can be understood, modified, and extended by other team members in the future.

Put briefly, a review should verify, clarify, and simplify the code, and everyone involved should learn from it. Verification is the immediate goal, and the others support it. Clear, simple code is easier to verify now, and easier to change and check again later. Authors learn from the suggestions and questions they get. Reviewers learn new techniques from the code they read, and find out what makes code clear to someone who did not write it.

### 48.2 What Reviewers Look For

When reviewing a colleague’s code, evaluate these key dimensions:

1.  **Reproducibility**:
    - Does the script run cleanly from start to finish in a fresh R session?
    - Are package dependencies managed reproducibly via [`{renv}`](https://rstudio.github.io/renv/) (see [Reproducible Environments](../chapters/reproducible-environments.llms.md#sec-reproducible-environments))?
    - Are file paths relative and constructed with [`{here}`](https://here.r-lib.org/) (see [Section 31](#sec-here-package-practices)), avoiding machine-specific absolute paths?
2.  **Code correctness and data integrity**:
    - Are data transformations and filtering steps logical and documented?
    - Are missing values (`NA`), edge cases, and empty groupings handled appropriately?
    - Are key variables assigned descriptive labels and measurement units where applicable (see [Section 14.8](#sec-variable-labels))?
3.  **Style and structure**:
    - Does the code follow the project’s R code style (see [R Code Style](../chapters/coding-style.llms.md#sec-r-code-style))?
    - Are long chunks broken into focused functions (see [Section 19](#sec-function-decomposition))?
    - Are variable and function names self-describing (see [Object Naming](../chapters/coding-style.llms.md#sec-object-naming))?
4.  **Documentation**:
    - Do comments explain non-obvious design choices or statistical assumptions (see [Section 14](#sec-documenting-code))?
    - Are architectural or analytical decisions documented with an ADR where appropriate (see [Section 15](#sec-adrs))?

### 48.3 How to Give Constructive Feedback

Effective code review builds a supportive, high-trust research culture:

- **Be kind and respectful**: Critique the code, not the author. Assume positive intent and acknowledge elegant solutions or clear documentation.
- **Be specific and actionable**: Explain why a change is recommended and provide concrete code suggestions or examples where possible.
- **Distinguish blocking vs. non-blocking comments**: Clearly separate essential correctness or reproducibility issues (blocking) from optional stylistic preferences or ideas for future exploration (non-blocking nits).
- **Ask clarifying questions**: When logic is unclear, ask the author to explain their intent before proposing a rewrite.

### 48.4 When to Approve

Approve a pull request when:

- All automated CI checks and workflows pass cleanly.
- The code runs end-to-end and produces expected outputs.
- All blocking review findings have been resolved or explicitly deferred to a tracked follow-up issue.
- The author has completed the pre-review quality checks in [Section 12](#sec-r-qa-checklist).

## 49 Getting Help with Code

When you encounter a coding problem, creating a **reprex** (minimal **repr**oducible **ex**ample) is one of the most effective ways to get help—and often helps you solve the problem yourself.

A good reprex ([Bryan et al. 2024](#ref-reprex)):

- Is **reproducible**: Contains all necessary code, including `library()` calls and data
- Is **minimal**: Strips away everything not directly related to your problem
- Uses small, simple example data (often built-in datasets)

**Why create a reprex:**

- 80% of the time, creating a reprex helps you discover the solution yourself
- 20% of the time, you’ll have a clear example that makes it easy for others to help you
- It respects others’ time by making your problem easy to understand and reproduce

**Include your session information.** The person helping you often needs to know which versions of R and of each package you use. `reprex::reprex(session_info = TRUE)` adds them at the end of the example. Read the result before you post it in public, because it lists the folders where your packages are installed, and a folder name often contains your username.

To add session information by default, open your personal `.Rprofile` with `usethis::edit_r_profile()`, and add this line:

``` r
options(reprex.session_info = TRUE)
```

R skips your personal `.Rprofile` in a project that has its own, as projects that use [`{renv}`](https://rstudio.github.io/renv/) do. There, set `session_info = TRUE` in the call. See the [reprex options](https://reprex.tidyverse.org/reference/reprex_options.html) for other defaults you can set.

**Resources:**

- [`{reprex}`](https://reprex.tidyverse.org/) package: Automates creation of reproducible examples
- [R for Data Science: Making a reprex](https://r4ds.hadley.nz/workflow-help.html#making-a-reprex) ([Wickham et al. 2023](#ref-wickham2023r4ds)): Step-by-step guide to creating effective reproducible examples

## 50 Additional Resources

### 50.1 Learning R

- R for Data Science ([Wickham et al. 2023](#ref-wickham2023r4ds)) - learn data science with the tidyverse
- [R for Epidemiology](https://www.r4epi.com/) - an introduction to R, with epidemiology examples
- [The Epidemiologist R Handbook](https://epirhandbook.com/) - task-oriented reference for applied epidemiology
- [R Graphics Cookbook](https://r-graphics.org/) - recipes for common `{ggplot2}` figures
- [R for Reproducible Scientific Analysis](https://swcarpentry.github.io/r-novice-gapminder/) - Software Carpentry’s introductory lesson
- [Building reproducible analytical pipelines with R](https://raps-with-r.dev/) - project-level reproducibility in R
- [Posit Recipes](https://posit.cloud/learn/recipes) - short, task-focused R code snippets
- [The Tidyverse Cookbook](https://rstudio-education.github.io/tidyverse-cookbook/) (edited by Garrett Grolemund) - tidyverse code recipes from 2020, each for one common task
- [Reproducible Medical Research with R](https://bookdown.org/pdr_higgins/rmrwr/) (Peter Higgins) - a self-teaching book for clinicians and other health researchers
- [R Workflow](https://hbiostat.org/rflow/) (Frank Harrell) - reproducible analysis and reporting for biostatistics, with Quarto, [`{data.table}`](https://rdatatable.gitlab.io/data.table/), and `{ggplot2}`
- [Modern R with the tidyverse](https://modern-rstats.eu/) (Bruno Rodrigues) - for beginners, from importing data to regression, machine learning, and reports. The 2022 version is unfinished, and two of its chapters are empty.
- [R for Graduate Students](https://bookdown.org/yih_huynh/Guide-to-R-Book/) (Y. Wendy Huynh) - a beginner’s guide from 2019 to managing and graphing data with the tidyverse
- [Notes for people teaching R for Data Science](https://github.com/rstudio-education/r4ds-instructors) - draft learning objectives and key points for most chapters of the book’s first edition

#### Learning base R first

Norm Matloff argues for starting with base R (see the [A Skeptical View](../chapters/coding-practices.llms.md#sec-tidyverse-skeptic) section). The following resources take that approach:

- [Getting Started in R: Tinyverse](https://eddelbuettel.github.io/gsir-te/Getting-Started-in-R-2e.pdf) (Saghir Bashir and Dirk Eddelbuettel) - an eight-page introduction that uses base R, `{data.table}`, and [`{tinyplot}`](https://grantmcdermott.com/tinyplot/)
- [R for Beginners](https://cran.r-project.org/doc/contrib/Paradis-rdebuts_en.pdf) (Emmanuel Paradis) - an older introduction to base R
- [Atomic R](https://book.stat385.org/) (David Dalpiaz) - a book in progress for a university course, on base R vectors, subsetting, control flow, and iteration

#### Coming to R from SAS or Stata

- [The sassy system](https://r-sassy.org/) - packages that bring familiar SAS concepts to R; its [`{procs}`](https://cran.r-project.org/package=procs) package provides versions of `proc freq`, `proc means`, `proc ttest`, `proc reg`, and other common procedures
- [R for SAS and SPSS Users](https://link.springer.com/book/10.1007/978-1-4614-0685-3) (Muenchen) - common SAS and SPSS tasks, done in R
- [SAS and R](https://www.routledge.com/SAS-and-R-Data-Management-Statistical-Analysis-and-Graphics-Second-Edition/Kleinman-Horton/p/book/9781466584495) (Kleinman and Horton) - side-by-side SAS and R code for data management and analysis
- [How to learn R as a SAS user](https://posit.co/blog/how-to-learn-r-as-a-sas-user/) - which R packages match familiar SAS tasks, and where to start
- [Foundation of the R Workflow / SAS to R](https://github.com/philbowsher/Foundation-of-the-R-Workflow-SAS-to-R) - slides from a 2020 workshop for SAS users
- [SAS Programming for R Users](https://github.com/sascommunities/sas-prog-for-r-users) - a free course for the opposite direction, for R users who need to work in SAS
- [Translating Stata to R](https://stata2r.github.io/) - Stata commands beside their R equivalents, with `{data.table}` for managing data and [`{fixest}`](https://lrberge.github.io/fixest/) for regression

### 50.2 Learning Python

- [Python Tutor](https://pythontutor.com/) - steps through a short program one line at a time and draws each variable and object in memory; it visualizes Python, Java, C, C++ and JavaScript (not R) and limits program length, so use it on small examples

### 50.3 General R Programming

- Advanced R ([Wickham 2019](#ref-wickham2019advr)) - deep dive into R programming and internals, including [functions](https://adv-r.hadley.nz/functions.html), [object-oriented systems](https://adv-r.hadley.nz/oo.html#oop-systems), and [debugging](https://adv-r.hadley.nz/debugging.html)
- [Deep R Programming](https://deepr.gagolewski.com/) (Marek Gagolewski) - a free textbook on base R, from vectors and functions to environments and compiled code
- [Mastering Software Development in R](https://bookdown.org/rdpeng/RProgDA/) (Roger Peng, Sean Kross, and Brooke Anderson) - how to write functions, build packages, and make new kinds of graphics
- [Software Engineering and R Programming: A Call for Research](https://journal.r-project.org/articles/RJ-2021-108/) (Melina Vidoni) - reviews studies of how people write, test, and review R code
- [S, R, and Data Science](https://journal.r-project.org/articles/RJ-2020-028/) (John Chambers) - how R grew out of S at Bell Labs, and why its design suits interactive data analysis
- [Debugging R code](https://www.maths.ed.ac.uk/~swood34/RCdebug/RCdebug.html) (Simon Wood) - debugging R and compiled code called from R
- [Differences between the base R and `{magrittr}` pipes](https://www.tidyverse.org/blog/2023/04/base-vs-magrittr-pipe/) - how `|>` and `%>%` behave differently
- [Spatial Data Science: With Applications in R](https://r-spatial.org/book) - spatial data analysis in R

### 50.4 Summary tables

- [`{gtsummary}`](https://www.danieldsjoberg.com/gtsummary/) - flexible demographics and summary tables; start here
- [`{table1}`](https://cran.r-project.org/package=table1) - HTML “Table 1” demographics tables
- [`{arsenal}`](https://cran.r-project.org/package=arsenal) - summary tables, from the Mayo Clinic
- `{procs}` (under “Coming to R from SAS or Stata” above) - SAS-style frequency and means tables

### 50.5 R Package Development

- R Packages ([Wickham and Bryan 2023](#ref-wickham2023rpkgs)) - comprehensive guide to R package development
- Tidyverse design guide ([Wickham 2023](#ref-wickham2023tidydesign)) - principles for designing R packages and APIs that are intuitive, composable, and consistent with tidyverse philosophy
- [usethis documentation](https://usethis.r-lib.org/) - workflow automation for R projects
- [devtools documentation](https://devtools.r-lib.org/) - essential development tools
- [pkgdown documentation](https://pkgdown.r-lib.org/) - create package websites
- [testthat documentation](https://testthat.r-lib.org/) - unit testing framework
- [R package workshop](https://combine-australia.github.io/r-pkg-dev/) (COMBINE) - the steps to build a small package for your own functions, written for R 3.6
- [Releasing to CRAN](https://r-pkgs.org/release.html) and the [CRAN Cookbook](https://contributor.r-project.org/cran-cookbook/) - preparing a CRAN submission (see also [Code Publication](../chapters/code-publication.llms.md))
- [CRAN incoming dashboard](https://r-hub.github.io/cransays/index.html) - an hourly view of which stage of CRAN’s review queue each submitted package is in
- [Contributing to R](https://contributor.r-project.org/) - getting involved with base R itself

### 50.6 Shiny Development

- Mastering Shiny ([Wickham 2021](#ref-wickham2021shiny)) - comprehensive guide to building web applications with Shiny
- Engineering Production-Grade Shiny Apps ([Fay et al. 2021](#ref-fay2021engineering)) - best practices for production Shiny applications

### 50.7 Git and Version Control

- Happy Git and GitHub for the useR ([Bryan 2023](#ref-bryan2023happygit)) - essential guide to using Git and GitHub with R
- [Pull request helpers in `{usethis}`](https://usethis.r-lib.org/articles/pr-functions.html) - the `pr_*()` workflow from R
- [Oh Shit, Git!?!](https://ohshitgit.com/) - plain-language fixes for common Git mistakes
- [`{saperlipopette}`](https://maelle.github.io/saperlipopette/) - practice Git rescue exercises from R
- [Git Magic](https://github.com/blynn/gitmagic) - source repository of a short, free Git book
- [`{gitdown}`](https://thinkr-open.github.io/gitdown/) - R package for documenting git commit history as a bookdown report, organized by patterns like tags or issues

Back to top

## References

Bryan, Jennifer. 2023. *Happy Git and GitHub for the useR*. <https://happygitwithr.com/>.

Bryan, Jennifer, Jim Hester, David Robinson, Hadley Wickham, and Christophe Dervieux. 2024. *Reprex: Prepare Reproducible Example Code via the Clipboard*. <https://reprex.tidyverse.org/>.

Fay, Colin, Sébastien Rochette, Vincent Guyader, and Cervan Girard. 2021. *Engineering Production-Grade Shiny Apps*. Chapman; Hall/CRC. <https://doi.org/10.1201/9781003029878>.

Matloff, Norm. 2019. “Tidyverse Skeptic: Why the Tidyverse Is Not a Good Vehicle for Teaching Noncoders.” <https://matloff.github.io/TidyverseSkeptic/Skeptic.html>.

Morris, Tim P., Ian R. White, and Michael J. Crowther. 2019. “Using Simulation Studies to Evaluate Statistical Methods.” *Statistics in Medicine* 38 (11): 2074–102. <https://doi.org/10.1002/sim.8086>.

Parnas, D. L. 1972. “On the Criteria to Be Used in Decomposing Systems into Modules.” *Communications of the ACM* 15 (12): 1053–58. <https://doi.org/10.1145/361598.361623>.

Reason, James. 2000. “Human Error: Models and Management.” *BMJ* 320 (7237): 768–70. <https://doi.org/10.1136/bmj.320.7237.768>.

Stevens, W. P., G. J. Myers, and L. L. Constantine. 1974. “Structured Design.” *IBM Systems Journal* 13 (2): 115–39. <https://doi.org/10.1147/sj.132.0115>.

Wickham, Hadley. 2019. *Advanced r*. 2nd ed. Chapman; Hall/CRC. <https://doi.org/10.1201/9781351201315>.

Wickham, Hadley. 2021. *Mastering Shiny*. O’Reilly Media. <https://mastering-shiny.org/>.

Wickham, Hadley. 2023. *Tidyverse Design Guide*. <https://design.tidyverse.org/>.

Wickham, Hadley, and Jennifer Bryan. 2023. *R Packages*. 2nd ed. O’Reilly Media. <https://r-pkgs.org/>.

Wickham, Hadley, Mine Çetinkaya-Rundel, and Garrett Grolemund. 2023. *R for Data Science*. 2nd ed. O’Reilly Media. <https://r4ds.hadley.nz/>.

Wickham, Hadley, Peter Danenberg, Gábor Csárdi, and Manuel Eugster. 2024. *Roxygen2: In-Line Documentation for r*. <https://roxygen2.r-lib.org/>.

Wilson, Greg, D. A. Aruliah, C. Titus Brown, et al. 2014. “Best Practices for Scientific Computing.” *PLoS Biology* 12 (1): e1001745. <https://doi.org/10.1371/journal.pbio.1001745>.

Wilson, Greg, Jennifer Bryan, Karen Cranston, Justin Kitzes, Lex Nederbragt, and Tracy K. Teal. 2017. “Good Enough Practices in Scientific Computing.” *PLOS Computational Biology* 13 (6): e1005510. <https://doi.org/10.1371/journal.pcbi.1005510>.
