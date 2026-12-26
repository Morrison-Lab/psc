# Analysis Pipelines

Code

Published

Last modified: 2026-12-25 16:09:38 (PST)

# 1 Benefits of a pipeline tool

An analysis usually has several steps: read the data, clean it, fit models, and make tables and figures. You can run the steps from numbered scripts or a [Bash script](../chapters/code-repositories.llms.md), but then you have to remember which steps to run again after each change. If you skip one, your results no longer match your code. If you run everything to be safe, you wait for steps that did not change.

A pipeline tool records which steps depend on which, and it runs only the steps that are out of date. In R, we recommend [`{targets}`](https://docs.ropensci.org/targets/).

A pipeline is worth setting up when:

- some steps take minutes or hours,
- several steps use the same intermediate result,
- or other people need to reproduce the whole analysis.

For a short analysis that runs in seconds, one Quarto document is simpler.

# 2 A small example

Install the packages with `install.packages(c("targets", "visNetwork"))`. A `{targets}` project has a file named `_targets.R` in its top folder. The functions that do the work go in the `R/` folder:

``` r
# R/functions.R
read_visits <- function(path) {
  readr::read_csv(file = path)
}

fit_model <- function(visits) {
  lm(formula = weight ~ age, data = visits)
}
```

> **NOTE:**
>
> **Definition 1 (Target)** A **target** is one step of a `{targets}` pipeline. It has a name and a command, which is the R code that computes its value.

> **NOTE:**
>
> **Example 1 (A pipeline with four targets)**  
>
> The `_targets.R` file lists the [target](#def-target)s:
>
> ``` r
> # _targets.R
> library(targets)
>
> tar_source() # loads the functions in R/
>
> list(
>   tar_target(
>     name = visits_file,
>     command = "data/visits.csv",
>     format = "file"
>   ),
>   tar_target(
>     name = visits,
>     command = read_visits(visits_file)
>   ),
>   tar_target(
>     name = model,
>     command = fit_model(visits)
>   ),
>   tar_target(
>     name = coefficients,
>     command = coef(model)
>   )
> )
> ```

You do not state the order. `{targets}` finds it from the names in each command: `model` uses `visits`, so `visits` runs first.

Then use these functions from the console:

| Function | What it does |
|----|----|
| `tar_visnetwork()` | Draws the [target](#def-target)s and what each one depends on |
| `tar_outdated()` | Lists the targets that need to run again |
| `tar_make()` | Runs the out-of-date targets in a new R session |
| `tar_read(model)` | Returns the saved value of `model` |

Table 1: Everyday `{targets}` functions

The first `tar_make()` runs all four targets. A second one skips all four. If you then edit `fit_model()`, `tar_make()` runs `model` again, and runs `coefficients` again only if the value of `model` changed.

The [`{targets}` user manual](https://books.ropensci.org/targets/) has a longer [walkthrough](https://books.ropensci.org/targets/walkthrough.html).

# 3 Good habits

- **Write each step as a function.** Short commands that call named functions keep `_targets.R` readable, and you can [test the functions](../chapters/coding-practices.llms.md#sec-r-testing) on their own.
- **Declare every input file with `format = "file"`.** Without it, `{targets}` tracks the text of the path and not the contents of the file, so new data would not trigger a new run.
- **Return a value instead of changing something.** `{targets}` saves the value that the [target](#def-target)’s command returns. If the command writes a file, return the file’s path and use `format = "file"`.
- **Record your package versions separately.** By default, `{targets}` does not rerun a step because a package was updated. Use a tool such as `{renv}` (see the chapter on [reproducible environments](../chapters/reproducible-environments.llms.md)). After a major update, run `tar_invalidate(everything())` and then `tar_make()` to rerun every step.
- **Do not commit the `_targets/` folder.** It holds the saved results, which can be large and can contain private data. `{targets}` puts a `.gitignore` file there that ignores everything except one metadata file, `_targets/meta/meta`, which you can commit or leave out.

# 4 Run steps in parallel

[Target](#def-target)s that do not depend on each other can run at the same time. Add a controller from [`{crew}`](https://wlandau.github.io/crew/) to `_targets.R`:

``` r
tar_option_set(
  controller = crew::crew_controller_local(workers = 2)
)
```

`tar_make()` then starts up to two background R sessions on your computer and sends each target to a free one.

To send targets to a computing cluster, use a controller from [`{crew.cluster}`](https://wlandau.github.io/crew.cluster/). It has one for each of these job schedulers:

- LSF
- PBS
- SGE
- Slurm

`{crew.cluster}` cannot always stop leftover jobs, so check the queue yourself after a run ends or fails.

# 5 Related packages

Other packages build on `{targets}`. Its author lists them on the [R Targetopia](https://wlandau.github.io/targetopia/packages.html) site. Three to start with:

- [`{tarchetypes}`](https://docs.ropensci.org/tarchetypes/) — shortcuts for common patterns, such as rendering a Quarto report as a [target](#def-target) or repeating a simulation
- [`{stantargets}`](https://docs.ropensci.org/stantargets/) — pipelines for Bayesian analyses with Stan
- [`{geotargets}`](https://docs.ropensci.org/geotargets/) — support for geospatial data

Back to top
