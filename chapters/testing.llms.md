# Testing

Code

Published

Last modified: 2026-12-30 18:57:44 (PST)

# 1 Your First Test

A test is a short piece of code that runs your code on an input whose correct answer you already know, and reports a failure if the result is different. You run all your tests after each change, so a change that breaks something shows up right away.

Most research code already gets checked once, by hand: you call the function in the console and look at the answer. A test saves that check, so you can repeat it with one command.

## 1.1 Write a function and its test

This function maps the values in `x` onto the range from 0 to 1. It stops with an error when all the values are the same, because the range would then be zero.

## R

``` r
# R/rescale.R
rescale <- function(x) {
  low <- min(x)
  high <- max(x)
  is_constant <- low == high
  if (is_constant) {
    cli::cli_abort(
      message = "{.arg x} needs at least two different values.",
      class = "rescale_constant_input_error"
    )
  }
  scaled <- (x - low) / (high - low)
  return(scaled)
}
```

## Python

``` python
# rescale.py
"""Rescale numeric values."""


def rescale(x):
    """Map the values in x onto the range from 0 to 1."""
    low = min(x)
    high = max(x)
    if low == high:
        raise ValueError("x needs at least two different values")
    return [(value - low) / (high - low) for value in x]
```

## Julia

``` julia
# src/MyPackage.jl, inside the module, which also has `export rescale`
function rescale(x)
    low, high = extrema(x)
    if low == high
        throw(ArgumentError("x needs at least two different values"))
    end
    return (x .- low) ./ (high - low)
end
```

The numbers 2, 4, and 6 should become 0, 0.5, and 1. The test says so:

## R

``` r
# tests/testthat/test-rescale.R
test_that("rescale() maps the range to 0 and 1", {
  x <- c(2, 4, 6)
  result <- rescale(x)
  expected <- c(0, 0.5, 1)
  expect_equal(result, expected)
})

test_that("rescale() rejects constant input", {
  x <- c(3, 3, 3)
  expect_error(
    object = rescale(x),
    class = "rescale_constant_input_error"
  )
})
```

The second test checks that bad input stops with the right error.

## Python

``` python
# test_rescale.py
import pytest

from rescale import rescale


def test_rescale_maps_range_to_0_and_1():
    result = rescale([2, 4, 6])
    assert result == pytest.approx([0, 0.5, 1])
```

## Julia

``` julia
# test/runtests.jl
using MyPackage
using Test

@testset "rescale" begin
    result = rescale([2, 4, 6])
    @test isapprox(result, [0, 0.5, 1])
end
```

Computers round most decimal numbers, so two calculations that should agree can differ in the last digits. `expect_equal()`, `pytest.approx()`, and `isapprox()` allow for a small difference. `identical()` in R does not, and neither does a plain `==` between numbers in Python or Julia.

## 1.2 Run the tests

| Language | Test tool | Where the tests go | Command |
|----|----|----|----|
| R | [`{testthat}`](https://testthat.r-lib.org/) | `tests/testthat/test-*.R` | `devtools::test()` in the R console |
| Python | [pytest](https://docs.pytest.org/) | `test_*.py` | `python -m pytest` in the terminal |
| Julia | [Test](https://docs.julialang.org/en/v1/stdlib/Test/), which comes with Julia | `test/runtests.jl` | `Pkg.test()` in the Julia console |

Table 1: Test tools for three languages

The R and Julia commands expect your code to be in a package:

- In R, `usethis::create_package()` makes a package, `usethis::use_testthat()` sets up its test folder, and `usethis::use_test("rescale")` creates the test file. `usethis::use_package("cli")` records that `rescale()` needs `{cli}`.

- In Julia, `Pkg.generate("MyPackage")` makes a package. In its folder, create the file `test/runtests.jl` yourself. Then start Julia in the package folder, and add each package that your tests load to the [test dependencies](https://pkgdocs.julialang.org/v1/creating-packages/#adding-tests-to-packages):

  ``` julia
  using Pkg
  Pkg.activate("test")
  Pkg.add("Test")
  ```

  To run the tests, switch back to the package itself:

  ``` julia
  Pkg.activate(".")
  Pkg.test()
  ```

The Python command works in any folder that holds the code and its tests. Install pytest first, with `python -m pip install pytest`.

## 1.3 Choose what to test first

You do not need a test for every line. Start with the code whose mistakes would be hard to see in the results:

- a function that many other steps use
- a calculation you wrote yourself, such as a score or a rate
- a step that joins, filters, or reshapes data
- a bug, when you fix it, so that it cannot come back unnoticed

Run the tests on every pull request too, as the [continuous integration](../chapters/continuous-integration.llms.md) chapter explains.

# 2 Testing Requirements

The examples in this section are in R. [Section 3](#sec-testing-python-julia) has Python and Julia versions of the error, random number, and snapshot examples. A *snapshot test* saves the output of one run and compares later runs with that saved copy.

**ALWAYS establish tests BEFORE modifying functions.** This ensures changes preserve existing behavior and new behavior is correctly validated.

## 2.1 Add New Tests for New Features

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

## 2.2 Use Snapshot Tests for Complex Output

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

## 2.3 Use Explicit Value Tests for Simple Output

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

## 2.4 Choosing Between Snapshot and Explicit Tests

The two styles answer different questions. A snapshot test asks “does this output still match what it looked like before?”; an explicit test asks “does this specific property equal this exact value?”. That difference drives every practical trade-off, as [Table 2](#tbl-snapshot-vs-explicit) summarizes:

|  | Snapshot test | Explicit test |
|----|----|----|
| Conciseness | High: one snapshot call pins the whole output, standing in for a long list of assertions, and the first run records the reference automatically | Lower: you write an assertion per property you care about, which adds up fast for complex outputs |
| Readability | Lower: the test shows *that* output is pinned, not *why* | Higher: each assertion documents an intended behavior |
| When output legitimately changes | One review-and-accept of the new snapshot | Rewrite the affected assertions by hand |
| Failure diagnosis | A diff of the whole output; the relevant change may be buried | Points at the exact property that broke |

Table 2: Trade-offs between snapshot and explicit tests

Each style has a characteristic failure mode to guard against:

- **Snapshot blindness.** Because a snapshot diff can be long, it is tempting to accept an updated snapshot without reading it — which silently converts a regression into the new expected output. Treat every `testthat::snapshot_accept()` like a code review: read the diff (`testthat::snapshot_review()`) before accepting.
- **Brittle snapshots.** Non-deterministic output (timestamps, random numbers, file paths) makes a snapshot fail on every run; seed or fix the inputs first (see the seeding advice under [Section 2.6](#sec-testing-best-practices)).
- **Assertion sprawl.** Explicitly asserting every field of a large object takes a page of fragile code — exactly the case where one snapshot is clearer.
- **Over-specified assertions.** Explicit tests pinned to incidental details (element order that doesn’t matter, formatting) fail on harmless refactors and train you to distrust them.

In practice the strongest suites combine both: explicit assertions pin the core logic (the value a calculation must produce, the condition an input must trigger), and a snapshot guards the surrounding large structure (the full prepared data frame, a printed summary) against unnoticed drift. The [`{testthat}` snapshotting vignette](https://testthat.r-lib.org/articles/snapshotting.html) covers the workflow — recording, reviewing, and accepting snapshots — in more depth. Indrajeet Patil’s slides, [Introduction to Snapshot Testing in R](https://www.indrapatil.com/intro-to-snapshot-testing/), show examples for text output, plots, and Shiny apps.

## 2.5 Testing Plots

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

## 2.6 Testing Best Practices

- **Seed randomness**: Use `withr::local_seed()` for reproducible tests (see [Section 2.7](#sec-local-seed))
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

## 2.7 Setting a Seed Inside a Function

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

# 3 Errors, Random Numbers, and Snapshots in Python and Julia

The advice in [Section 2](#sec-r-testing) applies in any language, but its examples use R. Python and Julia have their own forms of three of those practices. The examples use the `rescale()` function from [Section 1](#sec-first-test). The Python examples also need two more packages: run `python -m pip install numpy syrupy`. In Julia, add Random and ReferenceTests to the test dependencies.

## 3.1 Test that bad input stops with an error

Check the type of the error, not only its message. Both languages have built-in types for bad input:

## Python

``` python
def test_rescale_rejects_constant_input():
    with pytest.raises(ValueError, match="two different values"):
        rescale([3, 3, 3])
```

`match` also checks the message, and you can leave it out.

## Julia

``` julia
@testset "rescale rejects constant input" begin
    @test_throws ArgumentError rescale([3, 3, 3])
end
```

## 3.2 Test code that uses random numbers

Give the function a random number generator as an argument. A test can then pass in a generator with a known seed, and no other code is affected:

## Python

``` python
import numpy as np


def draw_sample(n, rng):
    return rng.normal(size=n)


def test_draw_sample_repeats_with_the_same_seed():
    first_rng = np.random.default_rng(1)
    second_rng = np.random.default_rng(1)
    first = draw_sample(5, first_rng)
    second = draw_sample(5, second_rng)
    np.testing.assert_array_equal(first, second)
```

## Julia

``` julia
using Random

draw_sample(n, rng) = randn(rng, n)

@testset "draw_sample repeats with the same seed" begin
    first_rng = Xoshiro(1)
    second_rng = Xoshiro(1)
    first_draw = draw_sample(5, first_rng)
    second_draw = draw_sample(5, second_rng)
    @test first_draw == second_draw
end
```

The same seed can give different numbers in a later version of NumPy or Julia, so do not write the drawn numbers themselves into a test. For Julia, [StableRNGs](https://github.com/JuliaRandom/StableRNGs.jl) has a generator whose numbers stay the same.

## 3.3 Compare output with a saved copy

Both languages have a package for snapshot tests, and [the trade-offs](#sec-snapshot-vs-explicit) are much the same as in R:

- In Python, [syrupy](https://github.com/syrupy-project/syrupy) adds a `snapshot` value that a pytest test can compare with. A new snapshot test fails until you run `python -m pytest --snapshot-update`, which saves the output. Run the same command to accept a change:

  ``` python
  def test_rescale_output_is_stable(snapshot):
      assert rescale([2, 4, 6]) == snapshot
  ```

- In Julia, [ReferenceTests](https://github.com/JuliaTesting/ReferenceTests.jl) compares a value with a saved file. The first run creates the file. To accept a change, set the environment variable `JULIA_REFERENCETESTS_UPDATE` to `true` and run the tests again:

  ``` julia
  using ReferenceTests

  result = rescale([2, 4, 6])
  @test_reference "references/rescale.txt" result
  ```

Commit the saved files, so that later runs, and other people’s runs, have a copy to compare with.

# 4 Test-Driven Development

[Test-driven development (TDD)](https://en.wikipedia.org/wiki/Test-driven_development) inverts the usual order of coding and testing: you write the test for a behavior *before* writing the code that implements it. The practice was popularized by Kent Beck, who developed it as part of extreme programming and described it in *Test-Driven Development: By Example* (2002).

Work proceeds in a short, repeated cycle (often called *red-green-refactor*):

1.  **Red.** Write a small test for the next behavior you want, and run it to confirm it fails — this proves the test can actually detect the missing behavior.
2.  **Green.** Write the simplest code that makes the test pass, resisting the urge to build ahead of the tests.
3.  **Refactor.** Clean up the code (and the tests) while everything stays green, leaning on the tests to catch anything the cleanup breaks.

Why it helps:

- The test pins down what the function *should* do before you are invested in what it happens to do, turning requirements into executable checks.
- Every unit of behavior ends up covered by construction, so later changes get regression protection for free.
- Code written to be testable tends toward small, single-purpose functions with explicit inputs and outputs — the same design that the [function-decomposition guidance](../chapters/coding-practices.llms.md#sec-function-decomposition) pushes toward.

You do not have to practice strict TDD to benefit from it. The testing guidance ([Section 2](#sec-r-testing)) already applies its core move — establish tests *before* modifying existing functions — and writing the test first is just that same discipline applied to new code as well. In R packages, the mechanics are light: `usethis::use_test()` creates the matching [`{testthat}`](https://testthat.r-lib.org/) test file, and `devtools::test()` runs the suite (see [R Packages, ch. “Testing basics”](https://r-pkgs.org/testing-basics.html)).

Back to top
