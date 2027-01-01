# Repeated Computations

Code

Published

Last modified: 2027-01-01 00:47:06 (PST)

# 1 Iterative Operations

Repeated computations come in two kinds, and the difference decides whether you can run them in parallel:

- Replications are independent of each other, so they can run in any order, or at the same time. Examples are bootstrap samples, simulated data sets, and one analysis for each outcome.
- Iterations each start from the result of the one before, so they must run in order. Examples are the steps of an optimizer and the draws of a Markov chain Monte Carlo (MCMC) sampler.

One program can hold both. When you run four MCMC chains, the chains are replications and can run at the same time, but the draws inside each chain are iterations.

People often call any repeated computation “iteration”, but `lapply()`, `purrr::map()`, and the similar functions in this section run replications. Write iterations as a loop, or with [`purrr::accumulate()`](https://purrr.tidyverse.org/reference/accumulate.html), which passes each result to the next step.

For replications, such as one analysis for each outcome, exposure, or subgroup, write a function that runs one of them, then call it once for each case with one of the functions in this section. These functions are not faster than a well-written `for` loop. [Their advantage is clarity](https://adv-r.hadley.nz/functionals.html): a loop says only that something repeats, but `lapply()` also says that each element gives one result.

## 1.1 `lapply()` and `sapply()`

`lapply()` is in base R. It calls a function on each element of a list or vector, and always returns a list:

``` r
results <- lapply(outcomes, function(y) {
  run_analysis(data, outcome = y)
})
```

`sapply()` does the same, then simplifies the list to a vector or matrix when it can. The type of its result therefore depends on the data, so use `sapply()` only at the console. In a script or package, use [`vapply()`](https://adv-r.hadley.nz/functionals.html#map-atomic), which stops with an error when a result does not have the type and length that you state:

``` r
means <- vapply(data_list, mean, FUN.VALUE = numeric(1))
```

## 1.2 `purrr::map()` Family

The functions in [`{purrr}`](https://purrr.tidyverse.org/) state the type of the result in their names:

``` r
library(purrr)

# Always returns a list
results <- map(outcomes, \(y) run_analysis(data, outcome = y))

# Returns a numeric vector, or stops with an error
means <- map_dbl(data_list, mean)
```

## 1.3 `base::Vectorize()` vs `purrr::map_*()`

`base::Vectorize()` and `{purrr}` solve different problems.

- Use `base::Vectorize()` when you already have a scalar function and want a quick base R wrapper that accepts vector inputs.
- Use `purrr::map_*()` when you go through a list or a list-column and want results of a known type.

## 1.4 Vary several arguments at once

Put the arguments in a data frame, with one row for each analysis. [`purrr::pmap()`](https://purrr.tidyverse.org/reference/pmap.html) calls the function once for each row, and matches the columns to the function’s arguments by name:

``` r
params <- tibble::tibble(
  outcome = c("outcome1", "outcome2", "outcome3"),
  exposure = c("exp1", "exp2", "exp3"),
  covariates = list(c("age", "sex"), "age", c("age", "sex", "bmi"))
)

results <- purrr::pmap(params, run_analysis, data = study_data)
```

To run every combination of the arguments, build the data frame with [`tidyr::expand_grid()`](https://tidyr.tidyverse.org/reference/expand_grid.html). Three outcomes and two exposures give six rows, and so six analyses:

``` r
params <- tidyr::expand_grid(
  outcome = c("outcome1", "outcome2", "outcome3"),
  exposure = c("exp1", "exp2")
)
```

The base R function `mapply()` also takes several arguments, but it differs from `pmap()` in two ways:

- `mapply()` simplifies its result when it can, as `sapply()` does. Set `SIMPLIFY = FALSE` to always get a list.
- `mapply()` recycles a shorter input to the length of the longest one, so it can hide a mistake in the inputs. `pmap()` recycles only an input of length 1, and stops with an error for any other mismatch.

## 1.5 Combine the results

When each result is a data frame, stack the results into one data frame with [`purrr::list_rbind()`](https://purrr.tidyverse.org/reference/list_c.html). Its `names_to` argument adds a column that records which result each row came from. The column holds the names of the list, or the position of each result when the list has no names:

``` r
all_results <- purrr::list_rbind(results, names_to = "analysis")
```

## 1.6 Parallel Processing

`lapply()`, `map()`, and `pmap()` run one replication at a time. Replications can also run at the same time, on several cores of the computer. With four cores, the best possible run time is a quarter of the original. The real time is longer, because R must start the worker processes and copy the data to them. Measure both versions before you keep the parallel one, since a short job can take longer in parallel.

### 1.6.1 `furrr::future_map()`

[`{furrr}`](https://furrr.futureverse.org/) has a parallel version of each `purrr::map_*()` function. First choose how many workers to use, then replace `map()` with `future_map()`:

``` r
library(future)
library(furrr)

# Leave one core free for the rest of the computer
plan(multisession, workers = availableCores(omit = 1))

results <- future_map(large_list, time_consuming_function, .progress = TRUE)

# Stop the workers
plan(sequential)
```

If the function uses random numbers, also pass [`.options = furrr_options(seed = TRUE)`](https://furrr.futureverse.org/reference/furrr_options.html), which gives each replication its own reproducible stream of random numbers.

If your code uses `lapply()`, [`future.apply::future_lapply()`](https://future.apply.futureverse.org/reference/future_lapply.html) is the matching parallel version, and it uses the same `plan()`.

### 1.6.2 `parLapply()`

`parallel::parLapply()` needs no extra package, because `{parallel}` comes with R:

``` r
library(parallel)

cl <- makeCluster(4)
results <- parLapply(cl, large_list, time_consuming_function)
stopCluster(cl)
```

The workers are new R sessions. Load each package that the function needs on them with `clusterEvalQ()`, and copy other objects to them with `clusterExport()`. `{furrr}` and `{future.apply}` find most of these packages and objects for you.

Always call `stopCluster()` at the end. Until then, the workers stay open and keep their memory.

## 1.7 Simulation Studies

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

Back to top

## References

Morris, Tim P., Ian R. White, and Michael J. Crowther. 2019. “Using Simulation Studies to Evaluate Statistical Methods.” *Statistics in Medicine* 38 (11): 2074–102. <https://doi.org/10.1002/sim.8086>.
