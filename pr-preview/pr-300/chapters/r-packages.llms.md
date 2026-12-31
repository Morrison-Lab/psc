# R Package Development

Code

Published

Last modified: 2026-12-31 11:59:14 (PST)

# 1 Essential R Package Development Tools

The following tools are essential for R package development:

## 1.1 usethis: Package Setup and Management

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

## 1.2 devtools: Development Workflow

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

### 1.2.1 Check your setup at the start of a work session

Problems that look like bugs in your code can come from an outdated tool. Two functions report on your setup:

- `devtools::dev_sitrep()` tells you whether R, RStudio, devtools, and the packages that your package depends on are up to date. On Windows, it also tells you whether the build tools (Rtools) are installed.
- `usethis::git_sitrep()` checks your Git user name and email, your GitHub access, and the remote repositories of the current project.

Run them when you start work after a break, or when something fails for no clear reason. In a project that uses [`{renv}`](https://rstudio.github.io/renv/), don’t update packages because of this report alone, since the project records the versions it needs.

### 1.2.2 Install a development version

A bug in a CRAN package may already be fixed in its development version. To install that version, use `install_dev()` from [`{remotes}`](https://remotes.r-lib.org/), which finds the package’s repository from its CRAN page:

``` r
remotes::install_dev("dplyr")
```

A development version can change or break at any time. Once the CRAN version has the fix, go back to it with `install.packages("dplyr")`. In a project that uses `{renv}`, the next `renv::snapshot()` records whichever version is installed, so tell your collaborators if you leave a development version there.

## 1.3 pkgdown: Package Websites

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

## 1.4 Alternatives to pkgdown

While [`{pkgdown}`](https://pkgdown.r-lib.org/) is the standard tool for creating package documentation websites, several alternatives exist that may better suit specific needs, particularly for generating multiple output formats beyond HTML.

### 1.4.1 altdoc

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

### 1.4.2 pkgsite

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

### 1.4.3 Quarto for Package Documentation

While not a dedicated package documentation tool, Quarto can be used to create sophisticated documentation websites for R packages, particularly when combined with custom scripts or tools like [`{ecodown}`](https://github.com/edgararuiz/ecodown) (experimental and intended for internal use).

**Discussion and resources:**

- [Quarto discussion on pkgdown alternative](https://github.com/orgs/quarto-dev/discussions/1591)
- pkgdown itself now supports Quarto vignettes (as of version 2.1.0)

**When to consider Quarto:**

- You want complete control over site structure and design
- You’re already using Quarto for other documentation
- You need advanced publishing features beyond what pkgdown offers
- You’re comfortable writing custom scripts for function reference extraction

### 1.4.4 Comparison Summary

| Tool | Complexity | Website Output | Multi-format Support | Customization | Best For |
|----|----|----|----|----|----|
| pkgdown | Standard | HTML | Limited (via Quarto vignettes) | Template-based | Most R packages, standard documentation needs |
| altdoc | Moderate | HTML | Yes (via Quarto-authored vignettes with download links) | Framework-dependent | Quarto-based workflows, flexible frameworks |
| pkgsite | Minimal | HTML | No | High (simple CSS) | Lightweight sites, custom styling |
| Quarto | Advanced | HTML (for websites) | Yes (native - can output to PDF, DOCX, reveal.js, EPUB) | Complete | Full control, advanced features |

**Recommendation:** Use pkgdown for most standard R package documentation needs. Consider altdoc when you prefer Quarto’s publishing system or want flexibility to choose between documentation frameworks (Quarto, Docsify, MkDocs, Docute). If you choose altdoc with Quarto, you can author vignettes to provide downloadable PDF and DOCX versions alongside the HTML website. Choose pkgsite for minimalist websites with easy CSS customization. Use Quarto directly only if you need complete control and are comfortable with more complex setup.

# 2 Complete Package Development Workflow

Here’s a typical workflow for developing an R package:

## 2.1 1. Initial Setup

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

## 2.2 2. Add Dependencies

``` r
# Add packages your project depends on
usethis::use_package("dplyr")
usethis::use_package("ggplot2")
usethis::use_package("readr")

# Add packages only needed for development/testing
usethis::use_package("testthat", type = "Suggests")
```

## 2.3 3. Write Functions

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

## 2.4 4. Document

``` r
# Generate documentation from roxygen2 comments
devtools::document()
```

## 2.5 5. Test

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

## 2.6 6. Check

``` r
# Comprehensive package check
devtools::check()
```

Fix any warnings or errors before proceeding.

## 2.7 7. Build Documentation Site

``` r
pkgdown::build_site()
```

## 2.8 8. Share and Publish

``` r
# Push to GitHub
# The pkgdown site can be automatically deployed to GitHub Pages
# using GitHub Actions
```

# 3 Version Numbers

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

# 4 NEWS File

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

# 5 README.Rmd and README.md

If your project uses `README.Rmd` (a README with executable R code), **always edit `README.Rmd`, never `README.md` directly.** `README.md` is auto-generated from `README.Rmd`.

To regenerate `README.md` after editing `README.Rmd`, use `devtools::build_readme()` (preferred for R packages):

``` r
devtools::build_readme()
```

Alternatively, you can use [`{rmarkdown}`](https://rmarkdown.rstudio.com/)’s `rmarkdown::render("README.Rmd")` if [`{devtools}`](https://devtools.r-lib.org/) is not available.

# 6 Quality Assurance Checklist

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

Back to top
