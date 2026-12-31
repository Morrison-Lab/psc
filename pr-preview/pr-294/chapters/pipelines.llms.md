# Analysis Pipelines

Code

Published

Last modified: 2026-12-31 02:22:27 (PST)

# 1 Benefits of a pipeline tool

An analysis usually has several steps: read the data, clean it, fit models, and make tables and figures. You can run the steps from numbered scripts or a [Bash script](../chapters/code-repositories.llms.md), but then you have to remember which steps to run again after each change. If you skip one, your results no longer match your code. If you run everything to be safe, you wait for steps that did not change.

A pipeline tool records which steps depend on which, and it runs only the steps that are out of date. In R, we recommend [`{targets}`](https://docs.ropensci.org/targets/), which the next sections cover. In Python or Julia, or in a project that mixes languages, we recommend Snakemake ([Section 6](#sec-snakemake)).

A pipeline is worth setting up when:

- some steps take minutes or hours,
- several steps use the same intermediate result,
- or other people need to reproduce the whole analysis.

For a short analysis that runs in seconds, one Quarto document is simpler.

# 2 A small example in R

Install the packages with `install.packages(c("targets", "visNetwork"))`. A [targets](https://docs.ropensci.org/targets/) project has a file named `_targets.R` in its top folder. The functions that do the work go in the `R/` folder:

``` downlit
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
> **Definition 1 (Target)** A **target** is one step of a [targets](https://docs.ropensci.org/targets/) pipeline. It has a name and a command, which is the R code that computes its value.

> **NOTE:**
>
> **Example 1 (A pipeline with four targets)**  
>
> The `_targets.R` file lists the [target](#def-target)s:
>
> ``` downlit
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

You do not state the order. [targets](https://docs.ropensci.org/targets/) finds it from the names in each command: `model` uses `visits`, so `visits` runs first.

Then use these functions from the console:

| Function | What it does |
|----|----|
| `tar_visnetwork()` | Draws the [target](#def-target)s and what each one depends on |
| `tar_outdated()` | Lists the targets that need to run again |
| `tar_make()` | Runs the out-of-date targets in a new R session |
| `tar_read(model)` | Returns the saved value of `model` |

Table 1: Everyday [targets](https://docs.ropensci.org/targets/) functions

The first `tar_make()` runs all four targets. A second one skips all four. If you then edit `fit_model()`, `tar_make()` runs `model` again, and runs `coefficients` again only if the value of `model` changed ([Figure 1](#fig-pipeline-rerun)).

[![Four boxes joined by arrows, in the order visits_file, visits, model, and coefficients. The first two are marked skipped. An arrow labelled 'you edit fit_model()' points to model, which is marked runs again. The last box, coefficients, is marked runs again only if model changed.](pipelines_files/figure-html/unnamed-chunk-1-1.svg)](pipelines_files/figure-html/unnamed-chunk-1-1.svg "Figure 1: What tar_make() does after you edit fit_model()")

Figure 1: What `tar_make()` does after you edit `fit_model()`

The [`{targets}` user manual](https://books.ropensci.org/targets/) has a longer [walkthrough](https://books.ropensci.org/targets/walkthrough.html).

# 3 Good habits with `{targets}`

- **Write each step as a function.** Short commands that call named functions keep `_targets.R` readable, and you can [test the functions](../chapters/testing.llms.md#sec-r-testing) on their own.
- **Declare every input file with `format = "file"`.** Without it, [targets](https://docs.ropensci.org/targets/) tracks the text of the path and not the contents of the file, so new data would not trigger a new run.
- **Return a value instead of changing something.** [targets](https://docs.ropensci.org/targets/) saves the value that the [target](#def-target)’s command returns. If the command writes a file, return the file’s path and use `format = "file"`.
- **Record your package versions separately.** By default, [targets](https://docs.ropensci.org/targets/) does not rerun a step because a package was updated. Use a tool such as [renv](https://rstudio.github.io/renv/) (see the chapter on [reproducible environments](../chapters/reproducible-environments.llms.md)). After a major update, run `tar_invalidate(everything())` and then `tar_make()` to rerun every step.
- **Do not commit the `_targets/` folder.** It holds the saved results, which can be large and can contain private data. [targets](https://docs.ropensci.org/targets/) puts a `.gitignore` file there that ignores everything except one metadata file, `_targets/meta/meta`, which you can commit or leave out.

# 4 Run `{targets}` steps in parallel

[Target](#def-target)s that do not depend on each other can run at the same time. Add a controller from [`{crew}`](https://wlandau.github.io/crew/) to `_targets.R`:

``` downlit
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

[crew.cluster](https://wlandau.github.io/crew.cluster/) cannot always stop leftover jobs, so check the queue yourself after a run ends or fails.

# 5 Related R packages

Other packages build on [targets](https://docs.ropensci.org/targets/). Its author lists them on the [R Targetopia](https://wlandau.github.io/targetopia/packages.html) site. Three to start with:

- [`{tarchetypes}`](https://docs.ropensci.org/tarchetypes/) — shortcuts for common patterns, such as rendering a Quarto report as a [target](#def-target) or repeating a simulation
- [`{stantargets}`](https://docs.ropensci.org/stantargets/) — pipelines for Bayesian analyses with Stan
- [`{geotargets}`](https://docs.ropensci.org/geotargets/) — support for geospatial data

# 6 Pipelines in Python and Julia

[Snakemake](https://snakemake.readthedocs.io/en/stable/) runs scripts in Python, Julia, or R, so it also suits a project that mixes languages. Each step reads files and writes files.

## 6.1 A small example

Install Snakemake in the same Python environment as the packages that your scripts use:

``` bash
python -m pip install snakemake pandas statsmodels
```

A Snakemake project has a file named `Snakefile` in its top folder. The scripts that do the work go in a `scripts/` folder.

> **NOTE:**
>
> **Definition 2 (Rule)** A **rule** is one step of a Snakemake pipeline. It names the step’s input files, its output files, and the script or command that makes the outputs from the inputs.

> **NOTE:**
>
> **Example 2 (A pipeline with two steps)**  
>
> The `Snakefile` lists the [rule](#def-snakemake-rule)s. The first one, `all`, names the files that the whole pipeline should make:
>
> ``` python
> # Snakefile
> rule all:
>     input:
>         "results/coefficients.csv",
>
>
> rule clean_visits:
>     input:
>         "data/visits.csv",
>     output:
>         "results/visits-clean.csv",
>     script:
>         "scripts/clean_visits.py"
>
>
> rule fit_model:
>     input:
>         "results/visits-clean.csv",
>     output:
>         "results/coefficients.csv",
>     script:
>         "scripts/fit_model.py"
> ```

You do not state the order. Snakemake finds it from the file names: `fit_model` reads `results/visits-clean.csv`, so `clean_visits`, which writes that file, runs first.

Inside a script, the `snakemake` object holds the [rule](#def-snakemake-rule)’s file names. Snakemake defines that object for you, so the script loads no package for it, in Python or in Julia. The script for `clean_visits` drops the rows with missing values:

``` python
# scripts/clean_visits.py
import pandas as pd

visits = pd.read_csv(snakemake.input[0])
visits.dropna().to_csv(snakemake.output[0], index=False)
```

Here is the script for `fit_model` in each language. For Julia, change the last line of the rule to `"scripts/fit_model.jl"`, and install the packages by running `using Pkg`, then `Pkg.add(["CSV", "DataFrames", "GLM"])`:

## Python

``` python
# scripts/fit_model.py
import pandas as pd
import statsmodels.formula.api as smf

visits = pd.read_csv(snakemake.input[0])
model = smf.ols(formula="weight ~ age", data=visits).fit()
model.params.to_csv(snakemake.output[0])
```

## Julia

``` julia
# scripts/fit_model.jl
using CSV, DataFrames, GLM

visits = CSV.read(snakemake.input[1], DataFrame)
model = lm(@formula(weight ~ age), visits)
CSV.write(snakemake.output[1], DataFrame(coeftable(model)))
```

In both files, the first column names the coefficient of each row. The Python file adds only the estimate. The Julia file also has the standard error, the test, and the confidence limits.

Then use these commands in a terminal:

| Command | What it does |
|----|----|
| `snakemake -n` | Lists the steps that need to run, and the reason for each |
| `snakemake --cores 1` | Runs the out-of-date steps, one at a time |
| `snakemake --cores 2` | Runs up to two steps at the same time |
| `snakemake --cores 1 --forceall` | Runs every step again |

Table 2: Everyday Snakemake commands

If you edit `scripts/fit_model.py`, the next run repeats `fit_model` and skips `clean_visits`. If you edit `scripts/clean_visits.py`, the next run repeats both, even when the new `results/visits-clean.csv` is the same as the old one. [targets](https://docs.ropensci.org/targets/) would skip the second step in that case.

The [Snakemake tutorial](https://snakemake.readthedocs.io/en/stable/tutorial/tutorial.html) works through a longer example.

## 6.2 Good habits

- **List your own modules as inputs.** Snakemake notices a change to a [rule](#def-snakemake-rule)’s script, but not a change to a file that the script imports. If `fit_model.py` imports `helpers.py`, add `"scripts/helpers.py"` to the rule’s input files, after the data file.
- **Do a dry run first.** `snakemake -n` shows what would run, before you spend hours on it.
- **Record your package versions separately.** A package update does not make Snakemake repeat a step, unless the rule names its own software environment. After a major update, run every step again with `--forceall`.
- **Do not commit the `.snakemake/` folder.** Snakemake keeps its own records there. Add the folder to `.gitignore`, along with any results that are large or private.

To send steps to a computing cluster, install an [executor plugin](https://snakemake.github.io/snakemake-plugin-catalog/), such as the one for [Slurm](https://snakemake.github.io/snakemake-plugin-catalog/plugins/executor/slurm.html).

## 6.3 Save one slow result in Julia

When a Julia project has one slow step and no chain of steps, [DrWatson](https://juliadynamics.github.io/DrWatson.jl/stable/save/) is simpler. Its `produce_or_load()` function runs your function the first time and saves the result. Later calls with the same settings load the saved file. To try this example, first run `using Pkg`, then `Pkg.add(["DrWatson", "JLD2"])`:

``` julia
using DrWatson, JLD2

function simulate(settings)
    draws = randn(settings["n"])
    return Dict("average" => sum(draws) / settings["n"])
end

settings = Dict("n" => 1_000_000)
result, file = produce_or_load(simulate, settings, "results")
```

The name of the saved file comes from the settings, not from the code. If you change [`simulate()`](https://rdrr.io/r/stats/simulate.html), delete the saved file or add `force = true` to the call.

Back to top
