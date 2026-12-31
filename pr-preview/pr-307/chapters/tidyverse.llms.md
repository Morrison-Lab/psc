# Tidyverse

Code

Published

Last modified: 2026-12-31 14:30:57 (PST)

Many pages of this guide refer to the Tidyverse. This page explicitly shows you how to transform your Base R tendencies to Tidyverse (or Data.Table, Tidyverse’s performance-optimized competitor). Unless your dataset is very large, we recommend that you code in Tidyverse rather than Base R. Tidyverse is quickly becoming [the gold standard](https://rviews.rstudio.com/2017/06/08/what-is-the-tidyverse/) in R data analysis and modern data science packages and code should use Tidyverse style and packages unless there’s a significant reason not to (i.e. big data pipelines that would benefit from Data.Table’s performance optimizations). Note that [`{dtplyr}`](https://dtplyr.tidyverse.org/) provides a data.table backend for dplyr, enabling you to use most of dplyr’s tidy syntax with data.table’s performance optimizations.

The package author has published R for Data Science ([Wickham et al. 2023](#ref-wickham2023r4ds)), which leans heavily on many Tidyverse packages and may be worth checking out.

## 1 Core Tidyverse Packages

The [tidyverse](https://www.tidyverse.org/) is a collection of R packages designed for data science that share an underlying design philosophy, grammar, and data structures. As of tidyverse 1.3.0, the following nine packages are included in the core tidyverse and are loaded automatically when you run `library(tidyverse)`:

### 1.1 [ggplot2](https://ggplot2.tidyverse.org/)

[`{ggplot2}`](https://ggplot2.tidyverse.org/) is a system for declaratively creating graphics, based on The Grammar of Graphics. You provide the data, tell ggplot2 how to map variables to aesthetics and what graphical primitives to use, and it takes care of the details.

### 1.2 [dplyr](https://dplyr.tidyverse.org/)

[`{dplyr}`](https://dplyr.tidyverse.org/) provides a grammar of data manipulation, providing a consistent set of verbs that solve the most common data manipulation challenges. Key functions include `filter()`, `select()`, `mutate()`, `summarize()`, and `arrange()`.

### 1.3 [tidyr](https://tidyr.tidyverse.org/)

[`{tidyr}`](https://tidyr.tidyverse.org/) provides a set of functions that help you get to tidy data. Tidy data is data with a consistent form: in brief, every variable goes in a column, and every column is a variable. Key functions include `pivot_longer()`, `pivot_wider()`, `separate()`, and `unite()`.

#### When to use dplyr vs tidyr

While both [`{dplyr}`](https://dplyr.tidyverse.org/) and [`{tidyr}`](https://tidyr.tidyverse.org/) work with data frames, they serve different purposes:

- **Use dplyr** for data manipulation within the current structure: filtering rows, selecting columns, creating new variables, summarizing data, or joining datasets. These operations work with your data as-is.

- **Use tidyr** for reshaping your data structure itself: converting between wide and long formats (`pivot_longer()`, `pivot_wider()`), splitting or combining columns (`separate()`, `unite()`), or handling missing values explicitly (`complete()`, `fill()`).

These packages work together seamlessly in data analysis workflows. A typical pattern is to use tidyr to reshape your data into the right structure, then use dplyr to manipulate and analyze it.

### 1.4 [readr](https://readr.tidyverse.org/)

[`{readr}`](https://readr.tidyverse.org/) provides a fast and friendly way to read rectangular data (like csv, tsv, and fwf). It is designed to flexibly parse many types of data found in the wild, while still cleanly failing when data unexpectedly changes.

### 1.5 [purrr](https://purrr.tidyverse.org/)

[`{purrr}`](https://purrr.tidyverse.org/) enhances R’s [functional programming](https://en.wikipedia.org/wiki/Functional_programming) (FP) toolkit by providing a complete and consistent set of tools for working with functions and vectors. Once you master the basic concepts, purrr allows you to replace many for loops with code that is easier to write and more expressive. See the [Iterative Operations](../chapters/iteration.llms.md#sec-iteration) section for more details on using purrr.

### 1.6 [tibble](https://tibble.tidyverse.org/)

[`{tibble}`](https://tibble.tidyverse.org/) is a modern re-imagining of the data frame, keeping what time has proven to be effective, and throwing out what it has not. Tibbles are data.frames that are lazy and surly: they do less and complain more forcing you to confront problems earlier, typically leading to cleaner, more expressive code.

### 1.7 [stringr](https://stringr.tidyverse.org/)

[`{stringr}`](https://stringr.tidyverse.org/) provides a cohesive set of functions designed to make working with strings as easy as possible. It is built on top of stringi, which uses the ICU C library to provide fast, correct implementations of common string manipulations.

### 1.8 [forcats](https://forcats.tidyverse.org/)

[`{forcats}`](https://forcats.tidyverse.org/) provides a suite of useful tools that solve common problems with factors. R uses factors to handle categorical variables, variables that have a fixed and known set of possible values.

### 1.9 [lubridate](https://lubridate.tidyverse.org/)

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

## 2 Base R to Tidyverse Translation

[Table 1](#tbl-base-to-tidyverse) is not exhaustive, but is a compact overview to begin to translate Base R into something better:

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

Table 1: Base R functions and their Tidyverse or other replacements

For a more extensive set of syntactical translations to Tidyverse, you can check out [this document](https://tavareshugo.github.io/data_carpentry_extras/base-r_tidyverse_equivalents/base-r_tidyverse_equivalents.html).

## 3 Programming with Tidyverse

Working with Tidyverse within functions can be somewhat of a pain due to non-standard evaluation (NSE) semantics. If you’re an avid function writer, we’d recommend checking out the following resources:

- [Programming with dplyr](https://dplyr.tidyverse.org/articles/programming.html) (package vignette)
- [Using dplyr in packages](https://dplyr.tidyverse.org/articles/in-packages.html) (package vignette)
- [Tidy Eval in 5 Minutes](https://www.youtube.com/watch?v=nERXS3ssntw) (video)
- [Data masking](https://rlang.r-lib.org/reference/topic-data-mask.html) (rlang documentation)
- [Evaluation](https://adv-r.hadley.nz/evaluation.html) (advanced details)
- [Data Frame Columns as Arguments to Dplyr Functions](https://www.brodrigues.co/blog/2016-07-18-data-frame-columns-as-arguments-to-dplyr-functions/) (blog)
- [Standard Evaluation for \*\_join](https://stackoverflow.com/questions/28125816/r-standard-evaluation-for-join-dplyr) (stackoverflow)

See also [Tidyverse Replacements](../chapters/coding-style.llms.md#sec-tidyverse-replacements)

## 4 A Skeptical View

Not everyone agrees that the Tidyverse should come first. In [*Tidyverse Skeptic*](https://matloff.github.io/TidyverseSkeptic/Skeptic.html) ([2019](#ref-matloff-tidyverse-skeptic), source on [GitHub](https://github.com/matloff/TidyverseSkeptic)), Norm Matloff argues that teaching R to noncoders through the Tidyverse is counterproductive. The essay is about teaching beginners, not about teaching computer science students or about whether R is a good tool for experienced coders (which Matloff calls a matter of personal taste). Its main points:

- **Keep it simple.** Base R (vectors, `$`, brackets, loops, `if`/`else`) is less abstract than the Tidyverse, so beginners reach useful analyses sooner.
- **Functional programming is hard for beginners.** Replacing loops with `{purrr}`-style function calls asks novices to master functions, which Matloff sees as the hardest part of R for them.
- **Pipes hinder debugging.** Code written as separate statements can be run and checked one line at a time, but a pipe is harder to step through, and beginners are the ones who make the most mistakes.
- **Narrow coverage looks like success.** Courses built around a few `{dplyr}` verbs leave students unable to use the many CRAN packages that expect base R idioms such as `$`, subscripting, and `summary()`.
- **Teach a mix.** Start with base R, then cover the Tidyverse (because it is popular) and `{data.table}` (because it is fast), so learners can choose the most convenient tool for each task.

Matloff also notes that `{ggplot2}` predates the Tidyverse, and while he praises Posit’s overall contribution to R, he raises concerns about one company steering an open-source ecosystem.

Our recommendation above still stands for day-to-day project code, but the essay is a useful counterweight: learn enough base R to read other people’s code, debug your own, and use the many packages that are not built around the Tidyverse.

The [tinyverse](https://www.tinyverse.org/) site makes a related argument about packages in general: each package you depend on can change and break your project, so add one only when it is worth the risk.

Back to top

## References

Matloff, Norm. 2019. “Tidyverse Skeptic: Why the Tidyverse Is Not a Good Vehicle for Teaching Noncoders.” <https://matloff.github.io/TidyverseSkeptic/Skeptic.html>.

Wickham, Hadley, Mine Çetinkaya-Rundel, and Garrett Grolemund. 2023. *R for Data Science*. 2nd ed. O’Reilly Media. <https://r4ds.hadley.nz/>.
