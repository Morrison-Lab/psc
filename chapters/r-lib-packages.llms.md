# r-lib Packages

Code

Published

Last modified: 2026-12-31 14:18:18 (PST)

The [r-lib](https://github.com/r-lib) GitHub organization, maintained primarily by the Posit team, hosts a collection of foundational R packages for package development, infrastructure, and general programming. These packages underpin much of the modern R ecosystem.

## 1 Package Development

### 1.1 [`{usethis}`](https://usethis.r-lib.org/)

[`{usethis}`](https://usethis.r-lib.org/) automates repetitive tasks that arise during project setup and development, both for R packages and non-package projects. It provides functions for setting up testing, CI, licenses, Git, and GitHub integrations, making it the go-to companion for `devtools`.

### 1.2 [`{devtools}`](https://devtools.r-lib.org/)

[`{devtools}`](https://devtools.r-lib.org/) provides a suite of tools for the R package development workflow. It wraps many lower-level tools such as `pkgbuild`, `pkgload`, and `rcmdcheck` behind a convenient interface. Key functions include `load_all()`, `document()`, `test()`, `check()`, and `install()`.

### 1.3 [`{roxygen2}`](https://roxygen2.r-lib.org/)

[`{roxygen2}`](https://roxygen2.r-lib.org/) lets you write documentation in-source, alongside the code it documents, using `#'` comment blocks. It generates `.Rd` files for the `man/` directory and updates `NAMESPACE`. It is the standard approach to R package documentation.

### 1.4 [`{pkgdown}`](https://pkgdown.r-lib.org/)

[`{pkgdown}`](https://pkgdown.r-lib.org/) builds a documentation website for an R package from its source. It converts `README`, vignettes, and function documentation into a navigable website, and integrates with GitHub Actions for automatic deployment.

### 1.5 [`{pkgload}`](https://pkgload.r-lib.org/)

[`{pkgload}`](https://pkgload.r-lib.org/) simulates the process of installing and loading a package, enabling rapid interactive development. It is the backend for `devtools::load_all()`.

### 1.6 [`{pkgbuild}`](https://pkgbuild.r-lib.org/)

[`{pkgbuild}`](https://pkgbuild.r-lib.org/) provides tools for building R packages, finding compilers, and checking whether a build environment (such as Rtools on Windows) is available.

### 1.7 [`{rcmdcheck}`](https://rcmdcheck.r-lib.org/)

[`{rcmdcheck}`](https://rcmdcheck.r-lib.org/) runs `R CMD check` from within R and captures the results in a structured format. It is used by CI systems and `devtools::check()`.

### 1.8 [`{remotes}`](https://remotes.r-lib.org/)

[`{remotes}`](https://remotes.r-lib.org/) installs R packages from remote sources including GitHub, GitLab, Bitbucket, URLs, and local files. It is a lightweight alternative to `devtools::install_github()`.

### 1.9 [`{pak}`](https://pak.r-lib.org/)

[`{pak}`](https://pak.r-lib.org/) installs R packages from CRAN, GitHub, and other sources, with fast parallel downloads and automatic system-dependency handling. It is r-lib’s modern alternative to `install.packages()` and `remotes` for interactive use.

### 1.10 [`{revdepcheck}`](https://revdepcheck.r-lib.org/)

[`{revdepcheck}`](https://revdepcheck.r-lib.org/) automates reverse dependency checking — checking that changes to a package do not break packages that depend on it. It is used by package maintainers before CRAN releases.

### 1.11 [`{desc}`](https://desc.r-lib.org/)

[`{desc}`](https://desc.r-lib.org/) provides tools for reading, writing, and manipulating `DESCRIPTION` files. It is used internally by `usethis` and other developer-facing tools.

### 1.12 [`{pkgcache}`](https://r-lib.github.io/pkgcache/)

[`{pkgcache}`](https://r-lib.github.io/pkgcache/) provides a local cache of CRAN-like metadata and package files, speeding up package installation. It is used internally by `pak`.

### 1.13 [`{lifecycle}`](https://lifecycle.r-lib.org/)

[`{lifecycle}`](https://lifecycle.r-lib.org/) manages the life cycle of functions and arguments, providing the experimental/superseded/deprecated badges and deprecation warnings used across the tidyverse and r-lib ecosystems.

## 2 Testing and Quality

### 2.1 [`{testthat}`](https://testthat.r-lib.org/)

[`{testthat}`](https://testthat.r-lib.org/) is the most widely used R testing framework. It provides a readable, expressive way to write unit tests for R packages, with functions like `expect_equal()`, `expect_error()`, and `expect_snapshot()`.

### 2.2 [`{covr}`](https://covr.r-lib.org/)

[`{covr}`](https://covr.r-lib.org/) measures and reports test coverage for R packages. It can generate HTML reports, submit results to Codecov, and is commonly integrated into CI pipelines.

### 2.3 [`{waldo}`](https://waldo.r-lib.org/)

[`{waldo}`](https://waldo.r-lib.org/) finds and describes differences between R objects. It provides clearer, more informative output than `identical()` or `all.equal()`, and is used internally by `testthat` to display test failures.

### 2.4 [`{lintr}`](https://lintr.r-lib.org/)

[`{lintr}`](https://lintr.r-lib.org/) performs static code analysis (linting) for R. It checks for style issues, potential errors, and common anti-patterns, and integrates with RStudio, VS Code, and CI pipelines.

## 3 Core Language and Infrastructure

### 3.1 [`{rlang}`](https://rlang.r-lib.org/)

[`{rlang}`](https://rlang.r-lib.org/) provides a low-level API for working with R’s core language features, including environments, quosures, symbols, and non-standard evaluation (tidy eval). It is a foundational dependency for tidyverse packages and tidy eval programming.

### 3.2 [`{vctrs}`](https://vctrs.r-lib.org/)

[`{vctrs}`](https://vctrs.r-lib.org/) defines a principled type system for R vectors, providing tools for coercion, casting, and size-stability. It underpins the consistent behavior of `dplyr` and `tidyr` across vector types.

### 3.3 [`{withr}`](https://withr.r-lib.org/)

[`{withr}`](https://withr.r-lib.org/) allows code to be run with temporarily modified global state — changing options, environment variables, working directories, or random seeds — and reliably restoring them afterward. Essential for writing side-effect-free tests.

### 3.4 [`{cli}`](https://cli.r-lib.org/)

[`{cli}`](https://cli.r-lib.org/) provides a rich toolkit for building command-line interfaces in R. It supports color, ANSI styling, progress bars, spinners, and formatted messages. It is the modern replacement for `crayon` and is used throughout the tidyverse.

### 3.5 [`{R6}`](https://r6.r-lib.org/)

[`{R6}`](https://r6.r-lib.org/) implements encapsulated, reference-based object-oriented programming in R. Unlike S3 or S4, R6 classes support mutable state and inheritance in a style familiar from Python or Java.

### 3.6 [`{cpp11}`](https://cpp11.r-lib.org/)

[`{cpp11}`](https://cpp11.r-lib.org/) provides a modern C++11 interface for interacting with R’s C API. It is a lightweight, header-only alternative to `Rcpp`, designed to simplify writing and debugging C++ extensions for R.

## 4 System and Process

### 4.1 [`{fs}`](https://fs.r-lib.org/)

[`{fs}`](https://fs.r-lib.org/) provides a cross-platform, uniform interface to file system operations. It replaces inconsistent base R file functions with a tidy API using `path_*()`, `file_*()`, `dir_*()`, and `link_*()` functions that always return character vectors.

### 4.2 [`{processx}`](https://processx.r-lib.org/)

[`{processx}`](https://processx.r-lib.org/) runs external system processes asynchronously or synchronously from R, with full control over stdin, stdout, and stderr. It is the backend for `callr`, and is used internally by `rcmdcheck`.

### 4.3 [`{callr}`](https://callr.r-lib.org/)

[`{callr}`](https://callr.r-lib.org/) calls R functions in separate R processes. This is useful for running code in a clean environment, isolating side effects, or parallelizing work. It builds on top of `processx`.

### 4.4 [`{ps}`](https://ps.r-lib.org/)

[`{ps}`](https://ps.r-lib.org/) provides a cross-platform API for listing, querying, and manipulating system processes from R. It is used internally by `processx` and `callr`.

## 5 HTTP and Web

### 5.1 [`{httr2}`](https://httr2.r-lib.org/)

[`{httr2}`](https://httr2.r-lib.org/) is a modern, pipe-friendly HTTP client for R. It replaces `httr` with a cleaner API, better support for OAuth, rate limiting, retries, and request/response bodies. Preferred for new code.

### 5.2 [`{httr}`](https://httr.r-lib.org/)

[`{httr}`](https://httr.r-lib.org/) is a widely-used HTTP client for R, providing wrappers for `GET()`, `POST()`, `PUT()`, `DELETE()`, and other HTTP verbs, as well as OAuth support. It has been superseded by `httr2` for new development.

### 5.3 [`{gh}`](https://gh.r-lib.org/)

[`{gh}`](https://gh.r-lib.org/) provides a minimal client for the GitHub REST API. It handles authentication and pagination, and is used internally by `usethis` for GitHub operations.

### 5.4 [`{gargle}`](https://gargle.r-lib.org/)

[`{gargle}`](https://gargle.r-lib.org/) provides authentication utilities for Google APIs, including OAuth 2.0, service accounts, and Application Default Credentials. It is used by `googledrive`, `googlesheets4`, and other Google-backed R packages.

## 6 Utilities

### 6.1 [`{here}`](https://here.r-lib.org/)

[`{here}`](https://here.r-lib.org/) builds file paths relative to the project root, so scripts work regardless of the current working directory. We recommend `{here}` for file paths (see the [here package](../chapters/coding-practices.llms.md#sec-here-package-practices) section).

### 6.2 [`{memoise}`](https://memoise.r-lib.org/)

[`{memoise}`](https://memoise.r-lib.org/) adds memoisation (function-call caching) to R functions. Wrapping an expensive, pure function with `memoise::memoise()` causes it to cache computed return values in memory or on disk, so repeated calls with identical arguments return instantly from cache instead of recomputing. It supports multiple storage backends via the `cache` argument (such as `cachem::cache_mem()` for in-memory caching and `cachem::cache_disk()` for persistent disk caching across sessions), and provides `memoise::forget()` to clear caches, `memoise::is.memoised()` to test whether a function is memoised, and `memoise::has_cache()` to check whether specific arguments have cached results. Use `{memoise}` only for deterministic functions without side effects (such as pure mathematical evaluations, stable API queries, or idempotent data processing pipelines). Never memoise stochastic simulation routines or functions that generate pseudorandom numbers; memoisation suppresses stochastic variation across repeated calls, silently collapsing random variability by returning stale cached draws.

### 6.3 [`{scales}`](https://scales.r-lib.org/)

[`{scales}`](https://scales.r-lib.org/) converts data values into perceptual properties and formats labels for dates, currencies, and percentages; it powers the scale system of [`{ggplot2}`](https://ggplot2.tidyverse.org/).

### 6.4 [`{sessioninfo}`](https://sessioninfo.r-lib.org/)

[`{sessioninfo}`](https://sessioninfo.r-lib.org/) collects and prints detailed information about the current R session, including package versions and sources. It is a more informative replacement for base R’s `sessionInfo()`.

### 6.5 [`{downlit}`](https://downlit.r-lib.org/)

[`{downlit}`](https://downlit.r-lib.org/) provides syntax highlighting for R code and automatically links function names to their documentation. It is used by `pkgdown` and Quarto for rendering R code in documentation websites.

### 6.6 [`{prettyunits}`](https://r-lib.github.io/prettyunits/)

[`{prettyunits}`](https://r-lib.github.io/prettyunits/) formats quantities such as file sizes, time durations, and byte counts in human-readable form. It is used internally by `devtools`, `remotes`, and progress-reporting packages.

### 6.7 [`{lobstr}`](https://lobstr.r-lib.org/)

[`{lobstr}`](https://lobstr.r-lib.org/) provides tools for visualizing R data structures, including shared-reference trees (`ref()`), abstract syntax trees (`ast()`), and object sizes (`obj_size()`). It is a useful learning and debugging tool.

### 6.8 [`{crayon}`](https://r-lib.github.io/crayon/)

[`{crayon}`](https://r-lib.github.io/crayon/) adds color and formatting to terminal output in R using ANSI codes. It has been largely superseded by `cli` but remains widely used in older code and packages.

### 6.9 [`{styler}`](https://styler.r-lib.org/)

[`{styler}`](https://styler.r-lib.org/) formats R code according to the tidyverse style guide. It provides an RStudio add-in and functions for styling individual files, packages, or projects. See the [Automated Code Styling](../chapters/coding-practices.llms.md#sec-auto-styling) section for more details.

### 6.10 [`{rex}`](https://rex.r-lib.org/)

[`{rex}`](https://rex.r-lib.org/) provides a human-readable interface for constructing regular expressions in R without having to write complex, unreadable regex strings manually. It allows regular expressions to be composed modularly using functions such as `rex()`, `character_class()`, `capture()`, and `some_of()`.

When using `{rex}` inside another R package:

- Add `rex` to `Imports` in the package `DESCRIPTION`.
- Call `rex::register_shortcuts(pkgname)` in `.onLoad()` to prevent `R CMD check` NOTEs regarding undefined global variables when using `rex` shortcuts in package code.
- Call `rex::rex(...)` to compile expressions into regular expression strings for use with functions like `grepl()`, `gsub()`, or [`{stringr}`](https://stringr.tidyverse.org/) functions.

## 7 GitHub Actions

### 7.1 [actions](https://github.com/r-lib/actions)

The [`r-lib/actions`](https://github.com/r-lib/actions) repository provides reusable GitHub Actions workflows for R package development. Commonly used actions include:

- `r-lib/actions/setup-r` — installs R
- `r-lib/actions/setup-renv` — restores an `renv` environment
- `r-lib/actions/check-r-package` — runs `R CMD check`
- `r-lib/actions/setup-r-dependencies` — installs package dependencies

These actions are widely used across R packages hosted on GitHub.

Back to top
