# Repeated Computations

Code

Published

Last modified: 2026-12-31 14:30:57 (PST)

# 1 Iterative Operations

Repeated computations come in two kinds, and the difference decides whether you can run them in parallel:

- Replications are independent of each other, so they can run in any order, or at the same time. Examples are bootstrap samples, simulated data sets, and one analysis for each outcome.
- Iterations each start from the result of the one before, so they must run in order. Examples are the steps of an optimizer and the draws of a Markov chain Monte Carlo (MCMC) sampler.

One program can hold both. When you run four MCMC chains, the chains are replications and can run at the same time, but the draws inside each chain are iterations.

People often call any repeated computation “iteration”, but `lapply()`, `purrr::map()`, and the similar functions in this section run replications. Write iterations as a loop, or with [`purrr::accumulate()`](https://purrr.tidyverse.org/reference/accumulate.html), which passes each result to the next step.

When applying analyses with different variations (outcomes, exposures, subgroups), use functional programming approaches:

## 1.1 `lapply()` and `sapply()`

``` r
# Apply function to each element
results <- lapply(outcomes, function(y) {
  run_analysis(data, outcome = y)
})

# Simplify to vector if possible
summary_stats <- sapply(data_list, mean)
```

## 1.2 `purrr::map()` Family

The `purrr` package provides type-stable alternatives:

``` r
library(purrr)

# Always returns a list
results <- map(outcomes, ~ run_analysis(data, outcome = .x))

# Type-specific variants
means <- map_dbl(data_list, mean)        # Returns numeric vector
models <- map(splits, ~ lm(y ~ x, data = .x))  # Returns list of models
```

## 1.3 `base::Vectorize()` vs `purrr::map_*()`

`base::Vectorize()` and [`{purrr}`](https://purrr.tidyverse.org/) solve different problems.

- Use `base::Vectorize()` when you already have a scalar function and want a quick base-R wrapper that accepts vector inputs.
- Use `purrr::map_*()` when you are iterating over lists or list-columns and want explicit, type-stable outputs (`map_dbl()`, `map_int()`, etc.) that compose naturally in tidyverse pipelines.

`base::Vectorize()` is often convenient for small, local wrappers. In contrast, [`{purrr}`](https://purrr.tidyverse.org/) is usually more idiomatic for analysis workflows because output types are explicit and iteration intent is clearer.

Also note that neither approach is parallel by default. For parallel execution, use `furrr::future_map()` from [`{furrr}`](https://furrr.futureverse.org/). If the function uses random numbers, also pass [`.options = furrr::furrr_options(seed = TRUE)`](https://furrr.futureverse.org/reference/furrr_options.html), which gives each replication its own reproducible stream of random numbers.

## 1.4 `purrr::pmap()` for Multiple Arguments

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

## 1.5 Parallel Processing

For computationally intensive work, use `future` and `furrr`:

``` r
library(future)
library(furrr)

# Set up parallel processing
plan(multisession, workers = availableCores() - 1)

# Parallel version of map()
results <- future_map(large_list, time_consuming_function, .progress = TRUE)
```

## 1.6 Simulation Studies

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

# 2 Repeating analyses with different variations

In many cases, we will need to apply our modeling on different combinations of interests (outcomes, exposures, etc.). We can certainly use a `for` loop to repeat the execution of a wrapper function, but generally, `for` loops request high memory usage and produce the results in long computation time.

Fortunately, R has some functions which implement looping in a compact form to help repeating your analyses with different variations (subgroups, outcomes, covariate sets, etc.) with better performances.

## 2.1 `lapply()` and `sapply()`

`lapply()` is a function in the base R package that applies a function to each element of a list and returns a list. It’s typically faster than `for`. Here is a simple generic example:

``` r
result <- lapply(
  X = mylist,
  FUN = func
)
```

There is another very similar function called `sapply()`. It also takes a list as its input, but if the output of the `func` is of the same length for each element in the input list, then `sapply()` will simplify the output to the simplest data structure possible, which will usually be a vector.

## 2.2 `mapply()` and `pmap()`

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

## 2.3 Parallel processing with `parallel` and `future` packages

One big drawback of `lapply()` is its long computation time, especially when the list length is long. Fortunately, computers nowadays must have multiple cores which makes parallel processing possible to help make computation much faster.

Assume you have a list called `mylist` of length 1000, and `lapply(X = mylist, FUN = func)` applies the function to each of the 1000 elements one by one in $T$ seconds. If we could execute the `func` in $n$ processors simultaneously, then ideally, we would shrink the computation time to $T/n$ seconds.

In practice, using functions under the `parallel` and the `future` packages, we can split `mylist` into smaller chunks and apply the function to each element of the several chunks in parallel in different cores to significantly reduce the run time.

### 2.3.1 `parLapply()`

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

### 2.3.2 `future_lapply()`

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

Back to top

## References

Morris, Tim P., Ian R. White, and Michael J. Crowther. 2019. “Using Simulation Studies to Evaluate Statistical Methods.” *Statistics in Medicine* 38 (11): 2074–102. <https://doi.org/10.1002/sim.8086>.
