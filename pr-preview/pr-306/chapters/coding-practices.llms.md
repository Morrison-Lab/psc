# R Coding Practices

Code

Published

Last modified: 2026-12-31 14:11:53 (PST)

These parts of coding practice have pages of their own:

- The [Software Design](../chapters/software-design.llms.md) page explains how to divide code into functions and files, apply the SOLID principles, keep it simple, and protect it with several layers of checks.
- The [Documenting Code](../chapters/documenting-code.llms.md) page explains how to write function documentation, script headers, comments, variable labels, and records of design decisions.
- The [R Package Development](../chapters/r-packages.llms.md) page describes the tools, the workflow, version numbers, and a quality checklist. The [r-lib Packages](../chapters/r-lib-packages.llms.md) page lists packages that help with package development.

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

## 4 Benchmarking

> **NOTE:**
>
> This section draws from the [Measuring Performance](https://adv-r.hadley.nz/perf-measure.html) and [Improving Performance](https://adv-r.hadley.nz/perf-improve.html) chapters in *Advanced R* by Hadley Wickham, along with documentation for [`{bench}`](https://bench.r-lib.org/) and [`{profvis}`](https://profvis.r-lib.org/).

Performance optimization starts with measurement. Benchmarking helps identify bottlenecks, compare alternative implementations, and ensure your code meets performance requirements. This section covers when and how to benchmark R code, with a focus on integration with package development workflows.

### 4.1 When to Benchmark

Benchmark when:

- **Choosing between implementations**: Compare different approaches to the same problem
- **Optimizing critical paths**: Identify and improve performance bottlenecks
- **Preventing regressions**: Ensure new code doesn’t slow down existing functionality
- **Processing large datasets**: Verify scalability for biostatistics/epidemiology workflows
- **Implementing computational methods**: Test algorithms involving bootstrapping, simulation, or resampling

Don’t benchmark prematurely. Write correct, readable code first, then measure to find what actually needs optimization.

### 4.2 Setting Up Benchmarking Infrastructure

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

### 4.3 Using bench for Performance Comparisons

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

### 4.4 Using profvis for Memory and CPU Profiling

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

### 4.5 Integration with Package Development Workflow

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

### 4.6 CI/CD Integration for Automated Benchmarking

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

### 4.7 Performance Testing with testthat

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

See the [Testing Requirements](../chapters/testing.llms.md#sec-r-testing) section for more on testing with [`{testthat}`](https://testthat.r-lib.org/).

### 4.8 Best Practices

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

### 4.9 Additional Resources

- [`{bench}`](https://bench.r-lib.org/) - Accurate benchmarking
- [`{profvis}`](https://profvis.r-lib.org/) - Interactive profiling
- [`{memoise}`](https://memoise.r-lib.org/) - Function-call caching to eliminate repeated bottlenecks (see the [`{memoise}`](../chapters/r-lib-packages.llms.md#sec-memoise) section)
- [Measuring Performance](https://adv-r.hadley.nz/perf-measure.html) chapter in Advanced R
- [Improving Performance](https://adv-r.hadley.nz/perf-improve.html) chapter in Advanced R
- [`{touchstone}`](https://github.com/lorenzwalthert/touchstone) - CI benchmarking with PR comments

## 5 Iterative Operations

Repeated computations come in two kinds, and the difference decides whether you can run them in parallel:

- Replications are independent of each other, so they can run in any order, or at the same time. Examples are bootstrap samples, simulated data sets, and one analysis for each outcome.
- Iterations each start from the result of the one before, so they must run in order. Examples are the steps of an optimizer and the draws of a Markov chain Monte Carlo (MCMC) sampler.

One program can hold both. When you run four MCMC chains, the chains are replications and can run at the same time, but the draws inside each chain are iterations.

People often call any repeated computation “iteration”, but `lapply()`, `purrr::map()`, and the similar functions in this section run replications. Write iterations as a loop, or with [`purrr::accumulate()`](https://purrr.tidyverse.org/reference/accumulate.html), which passes each result to the next step.

When applying analyses with different variations (outcomes, exposures, subgroups), use functional programming approaches:

### 5.1 `lapply()` and `sapply()`

``` r
# Apply function to each element
results <- lapply(outcomes, function(y) {
  run_analysis(data, outcome = y)
})

# Simplify to vector if possible
summary_stats <- sapply(data_list, mean)
```

### 5.2 `purrr::map()` Family

The `purrr` package provides type-stable alternatives:

``` r
library(purrr)

# Always returns a list
results <- map(outcomes, ~ run_analysis(data, outcome = .x))

# Type-specific variants
means <- map_dbl(data_list, mean)        # Returns numeric vector
models <- map(splits, ~ lm(y ~ x, data = .x))  # Returns list of models
```

### 5.3 `base::Vectorize()` vs `purrr::map_*()`

`base::Vectorize()` and [`{purrr}`](https://purrr.tidyverse.org/) solve different problems.

- Use `base::Vectorize()` when you already have a scalar function and want a quick base-R wrapper that accepts vector inputs.
- Use `purrr::map_*()` when you are iterating over lists or list-columns and want explicit, type-stable outputs (`map_dbl()`, `map_int()`, etc.) that compose naturally in tidyverse pipelines.

`base::Vectorize()` is often convenient for small, local wrappers. In contrast, [`{purrr}`](https://purrr.tidyverse.org/) is usually more idiomatic for analysis workflows because output types are explicit and iteration intent is clearer.

Also note that neither approach is parallel by default. For parallel execution, use `furrr::future_map()` from [`{furrr}`](https://furrr.futureverse.org/). If the function uses random numbers, also pass [`.options = furrr::furrr_options(seed = TRUE)`](https://furrr.futureverse.org/reference/furrr_options.html), which gives each replication its own reproducible stream of random numbers.

### 5.4 `purrr::pmap()` for Multiple Arguments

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

### 5.5 Parallel Processing

For computationally intensive work, use `future` and `furrr`:

``` r
library(future)
library(furrr)

# Set up parallel processing
plan(multisession, workers = availableCores() - 1)

# Parallel version of map()
results <- future_map(large_list, time_consuming_function, .progress = TRUE)
```

### 5.6 Simulation Studies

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

## 6 Reading and Saving Data

### 6.1 RDS Files (Preferred)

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

### 6.2 Data Files Inside a Package

An R package keeps the datasets that it offers to users in its `data/` folder. Those files are `.rda` files, which is another name for `.RData`. `usethis::use_data()` creates them, one dataset in each file. Packages are the one place where the `.rda` format is the normal choice. Data that only the package’s own functions use goes in `R/sysdata.rda`, which `usethis::use_data(internal = TRUE)` creates.

The `data/` folder has one advantage and two drawbacks:

- `devtools::load_all()` makes the datasets available without any further code.
- For the same reason, a script never shows where the data came from, which can confuse someone who reads it.
- Each dataset needs a documentation page. Without one, `R CMD check` gives a warning.

Never put private data in a package, because everyone who installs the package gets a copy. Keep it outside the repository, and read it with `readr::read_rds()`, so that the script shows the step.

### 6.3 CSV Files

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

## 7 Version Control and Collaboration

### 7.1 Git Branches and Tags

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

### 7.2 Git Submodules

A submodule is a Git repository inside another Git repository. Use one when several projects need the same files and you want each project to choose when it takes a new version. For example, this site keeps its shared math macros in a submodule called [`macros`](https://github.com/Morrison-Lab/macros).

The outer repository does not store the submodule’s files. It stores only the submodule’s address and the ID of one commit. This design explains most of the surprises below.

#### Everyday Commands

| Task | Command |
|----|----|
| Clone a repository and its submodules | `git clone --recurse-submodules <url>` |
| Fill in empty submodule folders, or match the recorded commits after a pull | `git submodule update --init --recursive` |
| Move a submodule to the newest commit on its remote branch | `git submodule update --remote <path>` |
| Add a submodule | `git submodule add <url> <path>` |

Table 1: Git submodule commands

#### Common Surprises

- **The folder is empty.** A plain `git clone` creates the submodule’s folder but does not fill it. Run `git submodule update --init --recursive`.
- **`git submodule update` does not bring in new work.** It checks out the commit that the outer repository records, even if the submodule has newer ones. To move to the newest commit, add `--remote`, and then commit the changed submodule folder in the outer repository.
- **A pull leaves the submodule looking modified.** `git pull` can change the recorded commit without changing the submodule’s files. Run `git submodule update --init --recursive` before you commit anything, or you could set the submodule back to its old version by accident.
- **Your changes belong to the other repository.** When you edit a file inside the submodule, commit and push it from inside that folder.
- **Commits inside a submodule can get left behind.** `git submodule update` leaves the submodule on no branch. If you commit there and then update again, Git moves to the recorded commit and no branch holds your work. Create or switch to a branch inside the submodule before you commit. If you have already lost track of a commit, `git reflog` inside the submodule lists it.
- **Other people cannot get the commit.** If you push the outer repository before you push the submodule, the outer one points to a commit that nobody else can download. Push the submodule first. `git push --recurse-submodules=check` refuses to push if you forgot.

For the full reference, see the [`git submodule` manual page](https://git-scm.com/docs/git-submodule).

## 8 Automated Code Styling

### 8.1 RStudio Built-in Formatting

Use RStudio’s built-in autoformatter (keyboard shortcut: `CMD-Shift-A` or `Ctrl-Shift-A`) to quickly format highlighted code.

### 8.2 styler Package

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

### 8.3 lintr Package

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

### 8.4 jarl (Fast Rust-Powered Linter)

[`{jarl}`](https://jarl.etiennebacher.com/) is a high-performance R linter written in Rust by Etienne Bacher. It checks many common style and syntax rules significantly faster than `{lintr}`, making it well-suited for fast pre-commit hooks and large codebases.

See also [Automated Tools](../chapters/coding-style.llms.md#sec-style-auto-style).

## 9 Object naming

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

## 10 Function calls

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

## 11 The here package

The `here` package is one great R package that helps multiple collaborators deal with the mess that is working directories within an R project structure. Let’s say we have an R project at the path `/home/oski/Some-R-Project`. My collaborator might clone the repository and work with it at some other path, such as `/home/bear/R-Code/Some-R-Project`. Dealing with working directories and paths explicitly can be a very large pain, and as you might imagine, setting up a Config with paths requires those paths to flexibly work for all contributors to a project. This is where the `here` package comes in, and [here is a great vignette describing it](https://here.r-lib.org/articles/here.html).

*See also [The here Package](../chapters/coding-style.llms.md#sec-here-package-style) for code style guidelines on using the here package.*

## 12 Integrating Box and Dropbox

Box and Dropbox are cloud-based file sharing systems that are useful when dealing with large files. When scripts generate large output files, the files can slow down the workflow if they are pushed to GitHub. If nobody pushes them, collaboration is difficult, since not everyone has a copy of each file, unless we duplicate files and share them manually. The files might also take up a lot of local storage. Box and Dropbox help us avoid these issues by automatically storing the files, reading data, and writing data back to the cloud.

Box and Dropbox are separate platforms, but we can use either one to store and share files. To use them, we can install the packages that have been created to integrate Box and Dropbox into R. The set-up instructions are detailed below.

Make sure to authenticate before reading and writing from either Box or Dropbox. The authentication commands should go in the configuration file; it only needs to be done once. This will prompt you to give your login credentials for Box and Dropbox and will allow your application to access your shared folders.

### 12.1 Box

Follow the instructions in this section to use the `boxr` package. Note that there are a few setup steps that need to be done on the box website before you can use the `boxr` package, [explained here](https://r-box.github.io/boxr/articles/boxr-app-interactive.html#create) in the section “Creating an Interactive App.” This gets the authentication keys that must be put in box. Once that is done, add the authentication keys to your code in the configuration file, with `box_auth(client_id = "<your_client_id>", client_secret = "<your_client_secret_id>")`. It is also important to set the default working directory so that the code can reference the correct folder in box: `box_setwd(<folder_id>)`. The folder ID is the sequence of digits at the end of the URL.

Further details can be found [here](https://github.com/r-box/boxr).

### 12.2 Dropbox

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

## 13 Tidyverse

Throughout this document there have been references to the Tidyverse, but this section is to explicitly show you how to transform your Base R tendencies to Tidyverse (or Data.Table, Tidyverse’s performance-optimized competitor). Unless your dataset is very large, we recommend that you code in Tidyverse rather than Base R. Tidyverse is quickly becoming [the gold standard](https://rviews.rstudio.com/2017/06/08/what-is-the-tidyverse/) in R data analysis and modern data science packages and code should use Tidyverse style and packages unless there’s a significant reason not to (i.e. big data pipelines that would benefit from Data.Table’s performance optimizations). Note that [`{dtplyr}`](https://dtplyr.tidyverse.org/) provides a data.table backend for dplyr, enabling you to use most of dplyr’s tidy syntax with data.table’s performance optimizations.

The package author has published R for Data Science ([Wickham et al. 2023](#ref-wickham2023r4ds)), which leans heavily on many Tidyverse packages and may be worth checking out.

## 14 Core Tidyverse Packages

The [tidyverse](https://www.tidyverse.org/) is a collection of R packages designed for data science that share an underlying design philosophy, grammar, and data structures. As of tidyverse 1.3.0, the following nine packages are included in the core tidyverse and are loaded automatically when you run `library(tidyverse)`:

### 14.1 [ggplot2](https://ggplot2.tidyverse.org/)

[`{ggplot2}`](https://ggplot2.tidyverse.org/) is a system for declaratively creating graphics, based on The Grammar of Graphics. You provide the data, tell ggplot2 how to map variables to aesthetics and what graphical primitives to use, and it takes care of the details.

### 14.2 [dplyr](https://dplyr.tidyverse.org/)

[`{dplyr}`](https://dplyr.tidyverse.org/) provides a grammar of data manipulation, providing a consistent set of verbs that solve the most common data manipulation challenges. Key functions include `filter()`, `select()`, `mutate()`, `summarize()`, and `arrange()`.

### 14.3 [tidyr](https://tidyr.tidyverse.org/)

[`{tidyr}`](https://tidyr.tidyverse.org/) provides a set of functions that help you get to tidy data. Tidy data is data with a consistent form: in brief, every variable goes in a column, and every column is a variable. Key functions include `pivot_longer()`, `pivot_wider()`, `separate()`, and `unite()`.

#### When to use dplyr vs tidyr

While both [`{dplyr}`](https://dplyr.tidyverse.org/) and [`{tidyr}`](https://tidyr.tidyverse.org/) work with data frames, they serve different purposes:

- **Use dplyr** for data manipulation within the current structure: filtering rows, selecting columns, creating new variables, summarizing data, or joining datasets. These operations work with your data as-is.

- **Use tidyr** for reshaping your data structure itself: converting between wide and long formats (`pivot_longer()`, `pivot_wider()`), splitting or combining columns (`separate()`, `unite()`), or handling missing values explicitly (`complete()`, `fill()`).

These packages work together seamlessly in data analysis workflows. A typical pattern is to use tidyr to reshape your data into the right structure, then use dplyr to manipulate and analyze it.

### 14.4 [readr](https://readr.tidyverse.org/)

[`{readr}`](https://readr.tidyverse.org/) provides a fast and friendly way to read rectangular data (like csv, tsv, and fwf). It is designed to flexibly parse many types of data found in the wild, while still cleanly failing when data unexpectedly changes.

### 14.5 [purrr](https://purrr.tidyverse.org/)

[`{purrr}`](https://purrr.tidyverse.org/) enhances R’s [functional programming](https://en.wikipedia.org/wiki/Functional_programming) (FP) toolkit by providing a complete and consistent set of tools for working with functions and vectors. Once you master the basic concepts, purrr allows you to replace many for loops with code that is easier to write and more expressive. See [Section 5](#sec-iteration) for more details on using purrr.

### 14.6 [tibble](https://tibble.tidyverse.org/)

[`{tibble}`](https://tibble.tidyverse.org/) is a modern re-imagining of the data frame, keeping what time has proven to be effective, and throwing out what it has not. Tibbles are data.frames that are lazy and surly: they do less and complain more forcing you to confront problems earlier, typically leading to cleaner, more expressive code.

### 14.7 [stringr](https://stringr.tidyverse.org/)

[`{stringr}`](https://stringr.tidyverse.org/) provides a cohesive set of functions designed to make working with strings as easy as possible. It is built on top of stringi, which uses the ICU C library to provide fast, correct implementations of common string manipulations.

### 14.8 [forcats](https://forcats.tidyverse.org/)

[`{forcats}`](https://forcats.tidyverse.org/) provides a suite of useful tools that solve common problems with factors. R uses factors to handle categorical variables, variables that have a fixed and known set of possible values.

### 14.9 [lubridate](https://lubridate.tidyverse.org/)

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

## 15 Base R to Tidyverse Translation

[Table 2](#tbl-base-to-tidyverse) is not exhaustive, but is a compact overview to begin to translate Base R into something better:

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

Table 2: Base R functions and their Tidyverse or other replacements

For a more extensive set of syntactical translations to Tidyverse, you can check out [this document](https://tavareshugo.github.io/data_carpentry_extras/base-r_tidyverse_equivalents/base-r_tidyverse_equivalents.html).

## 16 Programming with Tidyverse

Working with Tidyverse within functions can be somewhat of a pain due to non-standard evaluation (NSE) semantics. If you’re an avid function writer, we’d recommend checking out the following resources:

- [Programming with dplyr](https://dplyr.tidyverse.org/articles/programming.html) (package vignette)
- [Using dplyr in packages](https://dplyr.tidyverse.org/articles/in-packages.html) (package vignette)
- [Tidy Eval in 5 Minutes](https://www.youtube.com/watch?v=nERXS3ssntw) (video)
- [Data masking](https://rlang.r-lib.org/reference/topic-data-mask.html) (rlang documentation)
- [Evaluation](https://adv-r.hadley.nz/evaluation.html) (advanced details)
- [Data Frame Columns as Arguments to Dplyr Functions](https://www.brodrigues.co/blog/2016-07-18-data-frame-columns-as-arguments-to-dplyr-functions/) (blog)
- [Standard Evaluation for \*\_join](https://stackoverflow.com/questions/28125816/r-standard-evaluation-for-join-dplyr) (stackoverflow)

See also [Tidyverse Replacements](../chapters/coding-style.llms.md#sec-tidyverse-replacements)

## 17 A Skeptical View

Not everyone agrees that the Tidyverse should come first. In [*Tidyverse Skeptic*](https://matloff.github.io/TidyverseSkeptic/Skeptic.html) ([2019](#ref-matloff-tidyverse-skeptic), source on [GitHub](https://github.com/matloff/TidyverseSkeptic)), Norm Matloff argues that teaching R to noncoders through the Tidyverse is counterproductive. The essay is about teaching beginners, not about teaching computer science students or about whether R is a good tool for experienced coders (which Matloff calls a matter of personal taste). Its main points:

- **Keep it simple.** Base R (vectors, `$`, brackets, loops, `if`/`else`) is less abstract than the Tidyverse, so beginners reach useful analyses sooner.
- **Functional programming is hard for beginners.** Replacing loops with `{purrr}`-style function calls asks novices to master functions, which Matloff sees as the hardest part of R for them.
- **Pipes hinder debugging.** Code written as separate statements can be run and checked one line at a time, but a pipe is harder to step through, and beginners are the ones who make the most mistakes.
- **Narrow coverage looks like success.** Courses built around a few `{dplyr}` verbs leave students unable to use the many CRAN packages that expect base R idioms such as `$`, subscripting, and `summary()`.
- **Teach a mix.** Start with base R, then cover the Tidyverse (because it is popular) and `{data.table}` (because it is fast), so learners can choose the most convenient tool for each task.

Matloff also notes that `{ggplot2}` predates the Tidyverse, and while he praises Posit’s overall contribution to R, he raises concerns about one company steering an open-source ecosystem.

Our recommendation above still stands for day-to-day project code, but the essay is a useful counterweight: learn enough base R to read other people’s code, debug your own, and use the many packages that are not built around the Tidyverse.

The [tinyverse](https://www.tinyverse.org/) site makes a related argument about packages in general: each package you depend on can change and break your project, so add one only when it is worth the risk.

## 18 Coding with R and Python

If you’re using both R and Python, you may wish to check out the [Feather package](https://cran.r-project.org/package=feather) for exchanging data between the two languages [extremely quickly](https://blog.rstudio.com/2016/03/29/feather/).

## 19 Repeating analyses with different variations

In many cases, we will need to apply our modeling on different combinations of interests (outcomes, exposures, etc.). We can certainly use a `for` loop to repeat the execution of a wrapper function, but generally, `for` loops request high memory usage and produce the results in long computation time.

Fortunately, R has some functions which implement looping in a compact form to help repeating your analyses with different variations (subgroups, outcomes, covariate sets, etc.) with better performances.

### 19.1 `lapply()` and `sapply()`

`lapply()` is a function in the base R package that applies a function to each element of a list and returns a list. It’s typically faster than `for`. Here is a simple generic example:

``` r
result <- lapply(
  X = mylist,
  FUN = func
)
```

There is another very similar function called `sapply()`. It also takes a list as its input, but if the output of the `func` is of the same length for each element in the input list, then `sapply()` will simplify the output to the simplest data structure possible, which will usually be a vector.

### 19.2 `mapply()` and `pmap()`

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

### 19.3 Parallel processing with `parallel` and `future` packages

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

## 20 Reviewing Code

Peer code review is a collaborative practice that improves scientific rigor, fosters shared understanding, and catches bugs before analysis results are shared or published. The recommended pull request workflow, author and reviewer expectations, and response protocol are consolidated in [Collaborative Software Development](../chapters/collaborative-software-development.llms.md#sec-collab-dev).

### 20.1 Why We Review Code

Code review serves several vital purposes:

- **Error prevention**: Catching data processing and analytical bugs early, before findings enter manuscripts or reports.
- **Reproducibility**: Verifying that scripts execute cleanly from scratch without undocumented manual interventions or environment-specific dependencies.
- **Knowledge transfer**: Sharing analytical methods, R idioms, and package features across the team.
- **Maintainability**: Ensuring that analysis pipelines can be understood, modified, and extended by other team members in the future.

Put briefly, a review should verify, clarify, and simplify the code, and everyone involved should learn from it. Verification is the immediate goal, and the others support it. Clear, simple code is easier to verify now, and easier to change and check again later. Authors learn from the suggestions and questions they get. Reviewers learn new techniques from the code they read, and find out what makes code clear to someone who did not write it.

### 20.2 What Reviewers Look For

When reviewing a colleague’s code, evaluate these key dimensions:

1.  **Reproducibility**:
    - Does the script run cleanly from start to finish in a fresh R session?
    - Are package dependencies managed reproducibly via [`{renv}`](https://rstudio.github.io/renv/) (see [Reproducible Environments](../chapters/reproducible-environments.llms.md#sec-reproducible-environments))?
    - Are file paths relative and constructed with [`{here}`](https://here.r-lib.org/) (see [Section 11](#sec-here-package-practices)), avoiding machine-specific absolute paths?
2.  **Code correctness and data integrity**:
    - Are data transformations and filtering steps logical and documented?
    - Are missing values (`NA`), edge cases, and empty groupings handled appropriately?
    - Are key variables assigned descriptive labels and measurement units where applicable (see the [Variable labels](../chapters/documenting-code.llms.md#sec-variable-labels) section)?
3.  **Style and structure**:
    - Does the code follow the project’s R code style (see [R Code Style](../chapters/coding-style.llms.md#sec-r-code-style))?
    - Are long chunks broken into focused functions (see the [Function decomposition](../chapters/software-design.llms.md#sec-function-decomposition) section)?
    - Are variable and function names self-describing (see [Object Naming](../chapters/coding-style.llms.md#sec-object-naming))?
4.  **Documentation**:
    - Do comments explain non-obvious design choices or statistical assumptions (see the [Documenting Code](../chapters/documenting-code.llms.md#sec-documenting-code) page)?
    - Are architectural or analytical decisions documented with an ADR where appropriate (see the [Design Documentation with ADRs](../chapters/documenting-code.llms.md#sec-adrs) section)?

### 20.3 How to Give Constructive Feedback

Effective code review builds a supportive, high-trust research culture:

- **Be kind and respectful**: Critique the code, not the author. Assume positive intent and acknowledge elegant solutions or clear documentation.
- **Be specific and actionable**: Explain why a change is recommended and provide concrete code suggestions or examples where possible.
- **Distinguish blocking vs. non-blocking comments**: Clearly separate essential correctness or reproducibility issues (blocking) from optional stylistic preferences or ideas for future exploration (non-blocking nits).
- **Ask clarifying questions**: When logic is unclear, ask the author to explain their intent before proposing a rewrite.

### 20.4 When to Approve

Approve a pull request when:

- All automated CI checks and workflows pass cleanly.
- The code runs end-to-end and produces expected outputs.
- All blocking review findings have been resolved or explicitly deferred to a tracked follow-up issue.
- The author has completed the pre-review quality checks in the [Quality Assurance Checklist](../chapters/r-packages.llms.md#sec-r-qa-checklist) section.

## 21 Getting Help with Code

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

## 22 Additional Resources

### 22.1 Learning R

- R for Data Science ([Wickham et al. 2023](#ref-wickham2023r4ds)) - learn data science with the tidyverse
- Modern Data Science with R ([Baumer et al. 2021](#ref-baumer2021mdsr)) - a data science course in R, from graphics and data wrangling to modeling, SQL, and reproducible workflows. The authors also have a [draft of the third edition](https://mdsr-book.github.io/mdsr3e/) online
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
- [SAS and R](https://doi.org/10.1201/b17117) (Kleinman and Horton) - side-by-side SAS and R code for data management and analysis
- [How to learn R as a SAS user](https://posit.co/blog/how-to-learn-r-as-a-sas-user/) - which R packages match familiar SAS tasks, and where to start
- [Foundation of the R Workflow / SAS to R](https://github.com/philbowsher/Foundation-of-the-R-Workflow-SAS-to-R) - slides from a 2020 workshop for SAS users
- [SAS Programming for R Users](https://github.com/sascommunities/sas-prog-for-r-users) - a free course for the opposite direction, for R users who need to work in SAS
- [Translating Stata to R](https://stata2r.github.io/) - Stata commands beside their R equivalents, with `{data.table}` for managing data and [`{fixest}`](https://lrberge.github.io/fixest/) for regression

### 22.2 Learning Python

- [Python Tutor](https://pythontutor.com/) - steps through a short program one line at a time and draws each variable and object in memory; it visualizes Python, Java, C, C++ and JavaScript (not R) and limits program length, so use it on small examples

### 22.3 General R Programming

- Advanced R ([Wickham 2019](#ref-wickham2019advr)) - deep dive into R programming and internals, including [functions](https://adv-r.hadley.nz/functions.html), [object-oriented systems](https://adv-r.hadley.nz/oo.html#oop-systems), and [debugging](https://adv-r.hadley.nz/debugging.html)
- [Deep R Programming](https://deepr.gagolewski.com/) (Marek Gagolewski) - a free textbook on base R, from vectors and functions to environments and compiled code
- [Mastering Software Development in R](https://bookdown.org/rdpeng/RProgDA/) (Roger Peng, Sean Kross, and Brooke Anderson) - how to write functions, build packages, and make new kinds of graphics
- [Software Engineering and R Programming: A Call for Research](https://journal.r-project.org/articles/RJ-2021-108/) (Melina Vidoni) - reviews studies of how people write, test, and review R code
- [S, R, and Data Science](https://journal.r-project.org/articles/RJ-2020-028/) (John Chambers) - how R grew out of S at Bell Labs, and why its design suits interactive data analysis
- [Debugging R code](https://www.maths.ed.ac.uk/~swood34/RCdebug/RCdebug.html) (Simon Wood) - debugging R and compiled code called from R
- [Differences between the base R and `{magrittr}` pipes](https://www.tidyverse.org/blog/2023/04/base-vs-magrittr-pipe/) - how `|>` and `%>%` behave differently
- [Spatial Data Science: With Applications in R](https://r-spatial.org/book) - spatial data analysis in R

### 22.4 Summary tables

- [`{gtsummary}`](https://www.danieldsjoberg.com/gtsummary/) - flexible demographics and summary tables; start here
- [`{table1}`](https://cran.r-project.org/package=table1) - HTML “Table 1” demographics tables
- [`{arsenal}`](https://cran.r-project.org/package=arsenal) - summary tables, from the Mayo Clinic
- `{procs}` (under “Coming to R from SAS or Stata” above) - SAS-style frequency and means tables

### 22.5 R Package Development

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

### 22.6 Shiny Development

- Mastering Shiny ([Wickham 2021](#ref-wickham2021shiny)) - comprehensive guide to building web applications with Shiny
- Engineering Production-Grade Shiny Apps ([Fay et al. 2021](#ref-fay2021engineering)) - best practices for production Shiny applications

### 22.7 Git and Version Control

- Happy Git and GitHub for the useR ([Bryan 2023](#ref-bryan2023happygit)) - essential guide to using Git and GitHub with R
- [Pull request helpers in `{usethis}`](https://usethis.r-lib.org/articles/pr-functions.html) - the `pr_*()` workflow from R
- [Oh Shit, Git!?!](https://ohshitgit.com/) - plain-language fixes for common Git mistakes
- [`{saperlipopette}`](https://maelle.github.io/saperlipopette/) - practice Git rescue exercises from R
- [Git Magic](https://github.com/blynn/gitmagic) - source repository of a short, free Git book
- [`{gitdown}`](https://thinkr-open.github.io/gitdown/) - R package for documenting git commit history as a bookdown report, organized by patterns like tags or issues

Back to top

## References

Baumer, Benjamin S., Daniel T. Kaplan, and Nicholas J. Horton. 2021. *Modern Data Science with R*. 2nd ed. Chapman; Hall/CRC. <https://doi.org/10.1201/9780429200717>.

Bryan, Jennifer. 2023. *Happy Git and GitHub for the useR*. <https://happygitwithr.com/>.

Bryan, Jennifer, Jim Hester, David Robinson, Hadley Wickham, and Christophe Dervieux. 2024. *Reprex: Prepare Reproducible Example Code via the Clipboard*. <https://reprex.tidyverse.org/>.

Fay, Colin, Sébastien Rochette, Vincent Guyader, and Cervan Girard. 2021. *Engineering Production-Grade Shiny Apps*. Chapman; Hall/CRC. <https://doi.org/10.1201/9781003029878>.

Matloff, Norm. 2019. “Tidyverse Skeptic: Why the Tidyverse Is Not a Good Vehicle for Teaching Noncoders.” <https://matloff.github.io/TidyverseSkeptic/Skeptic.html>.

Morris, Tim P., Ian R. White, and Michael J. Crowther. 2019. “Using Simulation Studies to Evaluate Statistical Methods.” *Statistics in Medicine* 38 (11): 2074–102. <https://doi.org/10.1002/sim.8086>.

Wickham, Hadley. 2019. *Advanced r*. 2nd ed. Chapman; Hall/CRC. <https://doi.org/10.1201/9781351201315>.

Wickham, Hadley. 2021. *Mastering Shiny*. O’Reilly Media. <https://mastering-shiny.org/>.

Wickham, Hadley. 2023. *Tidyverse Design Guide*. <https://design.tidyverse.org/>.

Wickham, Hadley, and Jennifer Bryan. 2023. *R Packages*. 2nd ed. O’Reilly Media. <https://r-pkgs.org/>.

Wickham, Hadley, Mine Çetinkaya-Rundel, and Garrett Grolemund. 2023. *R for Data Science*. 2nd ed. O’Reilly Media. <https://r4ds.hadley.nz/>.
