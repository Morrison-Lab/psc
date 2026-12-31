# R Coding Practices

Code

Published

Last modified: 2026-12-31 13:50:27 (PST)

These parts of coding practice have pages of their own:

- The [Software Design](../chapters/software-design.llms.md) page explains how to divide code into functions and files, apply the SOLID principles, keep it simple, and protect it with several layers of checks.
- The [Documenting Code](../chapters/documenting-code.llms.md) page explains how to write function documentation, script headers, comments, variable labels, and records of design decisions.
- The [R Package Development](../chapters/r-packages.llms.md) page describes the tools, the workflow, version numbers, and a quality checklist. The [r-lib Packages](../chapters/r-lib-packages.llms.md) page lists packages that help with package development.
- The [Repeated Computations](../chapters/iteration.llms.md) page explains `lapply()`, `{purrr}`, parallel processing, and [simulation studies](../chapters/iteration.llms.md#sec-simulation-studies).
- The [Benchmarking](../chapters/benchmarking.llms.md) page explains how to measure speed and memory use.
- The [Reading and Saving Data](../chapters/data-files.llms.md) page explains file formats, file paths, Box, and Dropbox.
- The [Tidyverse](../chapters/tidyverse.llms.md) page describes the core packages and how to translate base R code.

The [Git and GitHub](../chapters/github.llms.md) page explains Git branches, tags, and submodules. The [Collaborative Software Development](../chapters/collaborative-software-development.llms.md) page explains code review.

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
- **Start small and grow the tool as it earns it.** A copy-pasted snippet becomes a function. A function used across analyses becomes a package (see the [Complete Package Development Workflow](../chapters/r-packages.llms.md#sec-r-workflow) section). A workflow copied between repositories becomes a shared, reusable one.
- **Build for your own repeated use first.** A tool that saves you an hour a week justifies itself quickly, and the discipline of packaging it (documentation, tests) makes it usable by the next person too.
- **Don’t gold-plate.** The tool only needs to beat doing the task by hand; polish it further only when its use grows to warrant it.

Much shared research infrastructure comes from exactly this pattern: the Morrison Lab’s [`{snapr}`](https://morrison-lab.github.io/snapr/) package packages snapshot-testing helpers, the [`{lms}`](https://github.com/Morrison-Lab/psc/tree/main/lms) linter package, written for the UCD-SERG lab manual and now kept in this guide’s repository, packages a shared lint configuration, and the [Morrison-Lab/gha](https://github.com/Morrison-Lab/gha) repository collects reusable CI workflows and composite actions shared across the Morrison Lab’s repositories.

## 3 Organizing scripts

Just as your data “flows” through your project, data should flow naturally through a script. Very generally, you want to:

1.  describe the work completed in the script in a comment header
2.  source your configuration file (`0-config.R`)
3.  load all your data
4.  do all your analysis/computation
5.  save your data.

Each of these sections should be “chunked together” using comments. See [this file](https://github.com/kmishra9/Flu-Absenteeism/blob/master/Master's%20Thesis%20-%20Spatial%20Epidemiology%20of%20Influenza/2a%20-%20Statistical-Inputs.R) for a good example of how to cleanly organize a file in a way that follows this “flow” and functionally separate pieces of code that are doing different things.

## 4 Automated Code Styling

### 4.1 RStudio Built-in Formatting

Use RStudio’s built-in autoformatter (keyboard shortcut: `CMD-Shift-A` or `Ctrl-Shift-A`) to quickly format highlighted code.

### 4.2 styler Package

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

### 4.3 lintr Package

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

### 4.4 jarl (Fast Rust-Powered Linter)

[`{jarl}`](https://jarl.etiennebacher.com/) is a high-performance R linter written in Rust by Etienne Bacher. It checks many common style and syntax rules significantly faster than `{lintr}`, making it well-suited for fast pre-commit hooks and large codebases.

See also [Automated Tools](../chapters/coding-style.llms.md#sec-style-auto-style).

## 5 Object naming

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

## 6 Function calls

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

## 7 Getting Help with Code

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

## 8 Additional Resources

### 8.1 Learning R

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

Norm Matloff argues for starting with base R (see the [A Skeptical View](../chapters/tidyverse.llms.md#sec-tidyverse-skeptic) section). The following resources take that approach:

- [Getting Started in R: Tinyverse](https://eddelbuettel.github.io/gsir-te/Getting-Started-in-R-2e.pdf) (Saghir Bashir and Dirk Eddelbuettel) - an eight-page introduction that uses base R, `{data.table}`, and [`{tinyplot}`](https://grantmcdermott.com/tinyplot/)
- [R for Beginners](https://cran.r-project.org/doc/contrib/Paradis-rdebuts_en.pdf) (Emmanuel Paradis) - an older introduction to base R
- [Atomic R](https://book.stat385.org/) (David Dalpiaz) - a book in progress for a university course, on base R vectors, subsetting, control flow, and iteration

#### Coming to R from SAS or Stata

- [The sassy system](https://r-sassy.org/) - packages that bring familiar SAS concepts to R; its [`{procs}`](https://cran.r-project.org/package=procs) package provides versions of `proc freq`, `proc means`, `proc ttest`, `proc reg`, and other common procedures
- [R for SAS and SPSS Users](https://link.springer.com/book/10.1007/978-1-4614-0685-3) (Muenchen) - common SAS and SPSS tasks, done in R
- [SAS and R](https://doi.org/10.1201/b17117) (Kleinman and Horton) - side-by-side SAS and R code for data management and analysis
- [How to learn R as a SAS user](https://posit.co/blog/how-to-learn-r-as-a-sas-user/) - which R packages match familiar SAS tasks, and where to start
- [Foundation of the R Workflow / SAS to R](https://github.com/philbowsher/Foundation-of-the-R-Workflow-SAS-to-R) - slides from a 2020 workshop for SAS users
- [SAS Programming for R Users](https://github.com/sascommunities/sas-prog-for-r-users) - a free course for the opposite direction, for R users who need to work in SAS
- [Translating Stata to R](https://stata2r.github.io/) - Stata commands beside their R equivalents, with `{data.table}` for managing data and [`{fixest}`](https://lrberge.github.io/fixest/) for regression

### 8.2 Learning Python

- [Python Tutor](https://pythontutor.com/) - steps through a short program one line at a time and draws each variable and object in memory; it visualizes Python, Java, C, C++ and JavaScript (not R) and limits program length, so use it on small examples

### 8.3 General R Programming

- Advanced R ([Wickham 2019](#ref-wickham2019advr)) - deep dive into R programming and internals, including [functions](https://adv-r.hadley.nz/functions.html), [object-oriented systems](https://adv-r.hadley.nz/oo.html#oop-systems), and [debugging](https://adv-r.hadley.nz/debugging.html)
- [Deep R Programming](https://deepr.gagolewski.com/) (Marek Gagolewski) - a free textbook on base R, from vectors and functions to environments and compiled code
- [Mastering Software Development in R](https://bookdown.org/rdpeng/RProgDA/) (Roger Peng, Sean Kross, and Brooke Anderson) - how to write functions, build packages, and make new kinds of graphics
- [Software Engineering and R Programming: A Call for Research](https://journal.r-project.org/articles/RJ-2021-108/) (Melina Vidoni) - reviews studies of how people write, test, and review R code
- [S, R, and Data Science](https://journal.r-project.org/articles/RJ-2020-028/) (John Chambers) - how R grew out of S at Bell Labs, and why its design suits interactive data analysis
- [Debugging R code](https://www.maths.ed.ac.uk/~swood34/RCdebug/RCdebug.html) (Simon Wood) - debugging R and compiled code called from R
- [Differences between the base R and `{magrittr}` pipes](https://www.tidyverse.org/blog/2023/04/base-vs-magrittr-pipe/) - how `|>` and `%>%` behave differently
- [Spatial Data Science: With Applications in R](https://r-spatial.org/book) - spatial data analysis in R

### 8.4 Summary tables

- [`{gtsummary}`](https://www.danieldsjoberg.com/gtsummary/) - flexible demographics and summary tables; start here
- [`{table1}`](https://cran.r-project.org/package=table1) - HTML “Table 1” demographics tables
- [`{arsenal}`](https://cran.r-project.org/package=arsenal) - summary tables, from the Mayo Clinic
- `{procs}` (under “Coming to R from SAS or Stata” above) - SAS-style frequency and means tables

### 8.5 R Package Development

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

### 8.6 Shiny Development

- Mastering Shiny ([Wickham 2021](#ref-wickham2021shiny)) - comprehensive guide to building web applications with Shiny
- Engineering Production-Grade Shiny Apps ([Fay et al. 2021](#ref-fay2021engineering)) - best practices for production Shiny applications

### 8.7 Git and Version Control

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

Wickham, Hadley. 2019. *Advanced r*. 2nd ed. Chapman; Hall/CRC. <https://doi.org/10.1201/9781351201315>.

Wickham, Hadley. 2021. *Mastering Shiny*. O’Reilly Media. <https://mastering-shiny.org/>.

Wickham, Hadley. 2023. *Tidyverse Design Guide*. <https://design.tidyverse.org/>.

Wickham, Hadley, and Jennifer Bryan. 2023. *R Packages*. 2nd ed. O’Reilly Media. <https://r-pkgs.org/>.

Wickham, Hadley, Mine Çetinkaya-Rundel, and Garrett Grolemund. 2023. *R for Data Science*. 2nd ed. O’Reilly Media. <https://r4ds.hadley.nz/>.
