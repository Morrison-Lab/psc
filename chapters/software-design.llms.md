# Software Design

Code

Published

Last modified: 2027-01-02 02:29:01 (PST)

# 1 Modular design

[Modular programming](https://en.wikipedia.org/wiki/Modular_programming) splits a program into separate **modules**, each of which does one job and can be understood, tested and changed on its own. In R and Python, a module can be a function, a file or a package. Splitting a problem into such parts is called [decomposition](https://en.wikipedia.org/wiki/Decomposition_(computer_science)). Guides to scientific computing recommend it: Wilson et al. ([2014](#ref-wilson2014best)) advise modularizing code rather than copying and pasting it, and Wilson et al. ([2017](#ref-wilson2017good)) advise decomposing programs into functions.

Each module has an **interface** and an **implementation**. The interface is what other code may rely on: for an R function, its name, arguments and return value; for a package, its exported functions ([Wickham and Bryan 2023](#ref-wickham2023rpkgs)). The implementation is everything else. Code that calls a module depends only on its interface, so the smaller the interface, the more of the module you can change without changing that code.

Two properties describe how well a program is divided ([Stevens et al. 1974](#ref-stevens1974structured)):

- **Cohesion** is how closely the parts inside one module belong together. Aim for high cohesion: a file that cleans one dataset is more cohesive than a `utils.R` file that holds every helper in the project.
- **Coupling** is how strongly one module depends on another, for example on its internal details or on shared global state. Aim for low coupling: a script that calls a function from another file is less coupled than one that `source()`s that file and then uses the intermediate objects it created.

## 1.1 Decide what each module hides

Parnas ([1972](#ref-parnas1972criteria)) described two ways to split the same program into modules. One split followed the steps of the program in order. The other gave each module one design decision that was likely to change, such as a file format or a data structure, and hid that decision behind the module’s interface. Parnas argued that the second split is easier to change, because a change to one of those decisions touches only one module. This approach is called **information hiding**.

In a data analysis, decisions that often change include:

- the format and location of the raw data;
- how a variable is coded or cleaned;
- which model is fitted.

Give each decision its own function or file. For example, suppose that only `read_survey_data()` knows that the survey arrives as a CSV file:

``` r
read_survey_data <- function(path) {
  readr::read_csv(path, show_col_types = FALSE)
}
```

If the survey later moves into a database, you change only `read_survey_data()`, and the code that calls it keeps working:

``` r
raw_data <- read_survey_data(here::here("data", "survey.csv"))
clean_data <- clean_survey_data(raw_data)
model <- fit_coverage_model(clean_data)
```

## 1.2 Decide when to make something a module

A useful test is whether you can state the code’s job in one sentence and name its inputs and outputs. If you can, it is a candidate for its own function. Move a set of functions into a package only once several projects use them, since a package adds documentation, tests and releases to maintain (see the [Complete Package Development Workflow](../chapters/r-packages.llms.md#sec-r-workflow) section).

## 1.3 The SOLID principles

Robert C. Martin described five principles for dividing a program into classes, and Michael Feathers named them with the acronym SOLID ([Wikipedia contributors 2026](#ref-wikipedia_solid)). Data analyses use more functions and files than classes, and each principle has a version for them:

- *Single responsibility:* a class has only one reason to change. Give each function one reason to change too. A function that both fits a model and formats a table has two.
- *Open–closed:* you can extend code without modifying it. Pass the step that varies as an argument, as in the example that follows.
- *Liskov substitution:* code that works with a class also works with its subclasses. When several functions fill the same role, give them the same arguments and the same kind of return value. Then any of them can replace another.
- *Interface segregation:* no code depends on methods that it does not use. If a function uses one setting, pass that setting rather than the project’s whole list of settings.
- *Dependency inversion:* code depends on abstractions rather than on specific details. Make an analysis function take a data frame rather than the path to a CSV file. The function then works wherever the data come from.

For example, this function finds the residual standard deviation of a model for ozone, in R’s built-in `airquality` data. The Python version needs two packages: run `python -m pip install numpy statsmodels`. Every new model means editing the function:

## R

``` r
residual_sd <- function(data, shape) {
  if (shape == "line") {
    model <- stats::lm(Ozone ~ Temp, data = data)
  } else if (shape == "curve") {
    model <- stats::lm(Ozone ~ Temp + I(Temp^2), data = data)
  }
  stats::sigma(model)
}
```

## Python

``` python
import numpy as np
import statsmodels.api as sm

# Downloads a copy of R's airquality data
airquality = sm.datasets.get_rdataset("airquality", "datasets").data


def residual_sd(data, shape):
    complete = data.dropna(subset=["Ozone", "Temp"])
    if shape == "line":
        coefficients = np.polyfit(complete["Temp"], complete["Ozone"], deg=1)
    elif shape == "curve":
        coefficients = np.polyfit(complete["Temp"], complete["Ozone"], deg=2)
    residuals = complete["Ozone"] - np.polyval(coefficients, complete["Temp"])
    degrees_of_freedom = len(complete) - len(coefficients)
    return np.sqrt(np.sum(residuals**2) / degrees_of_freedom)
```

The next version takes the fitting function as an argument. A new model is a new function, and `residual_sd()` stays as it is. The Python version uses the packages and the data that the first version loaded:

## R

``` r
residual_sd <- function(data, fit_model) {
  model <- fit_model(data)
  stats::sigma(model)
}

fit_line <- function(data) {
  stats::lm(Ozone ~ Temp, data = data)
}

fit_curve <- function(data) {
  stats::lm(Ozone ~ Temp + I(Temp^2), data = data)
}

residual_sd(airquality, fit_line) # 23.7 ppb
residual_sd(airquality, fit_curve) # 22.5 ppb
```

## Python

``` python
def residual_sd(data, fit_model):
    complete = data.dropna(subset=["Ozone", "Temp"])
    coefficients = fit_model(complete)
    residuals = complete["Ozone"] - np.polyval(coefficients, complete["Temp"])
    degrees_of_freedom = len(complete) - len(coefficients)
    return np.sqrt(np.sum(residuals**2) / degrees_of_freedom)


def fit_line(data):
    return np.polyfit(data["Temp"], data["Ozone"], deg=1)


def fit_curve(data):
    return np.polyfit(data["Temp"], data["Ozone"], deg=2)


residual_sd(airquality, fit_line)  # 23.7 ppb
residual_sd(airquality, fit_curve)  # 22.5 ppb
```

Each extra function is one more name for a reader to follow. If a script fits one model and nobody plans to add another, fit that model directly.

# 2 Function decomposition

Function decomposition improves code readability and maintainability by breaking complex logic into focused, reusable units. When a function becomes too long or handles too many concerns, split it into smaller helper functions with clear responsibilities.

Key goals of decomposition include:

- Breaking a big problem into smaller subproblems that are easier to reason about
- Making code easier to read, review, and test
- Pushing low-level complexity “downward” into helper functions so the main workflow stays clear

## 2.1 Decide when to decompose a function

Consider decomposition when one or more of these are true:

- A function is doing multiple jobs (validation, transformation, modeling, and formatting)
- Most of the function body is a single `if`-`else`; split the two cases into separate functions so each path has a clear name and contract
- You need comments to explain every few lines just to follow the logic
- You are repeating the same block in multiple places, or you are about to copy and paste a block for the first time. Some people wait until the second or third copy, but by then you have to find every copy, and some may have changed.
- The function is too long to take in at once (see [Section 4](#sec-function-length-limits))
- You want to test one part of a workflow independently of the rest
- The current function is hard to scan because implementation details hide the main idea

## 2.2 Decompose a function step by step

A practical sequence is:

1.  Write down the top-level steps in plain language.
2.  Extract one step at a time into a helper function.
3.  Give each helper a single, specific contract (inputs, outputs, and assumptions).
4.  Keep the orchestration function short, so it reads like a workflow outline.
5.  Add or update tests around each helper and the top-level function.

## 2.3 Top-down and bottom-up design

The [step-by-step sequence](#sec-decompose-in-practice) starts from the top: name the top-level steps first, then write a function for each. This is top-down design, also called stepwise refinement, and a step that is still too large can be refined the same way. The opposite is bottom-up design: write and test the small pieces first, then combine them into larger functions until the top-level workflow exists. See [Bottom-up and top-down approaches](https://en.wikipedia.org/wiki/Bottom-up_and_top-down_approaches#Software_development) for more on both approaches, including how top-down design spread in software in the 1970s.

Each approach has a strength and a typical risk:

- Top-down design keeps the overall workflow clear, but the lowest-level functions are written and tested last, so problems in them surface late. Writing a short stub for each step, a placeholder that returns a fixed value, lets the top-level function run and be tested early.
- Bottom-up design gets working, tested pieces quickly, and those pieces are easy to reuse. But the pieces may not fit together, because they were written before the workflow that calls them.

Most software projects combine the two. Sketch the top-level workflow first, so the pieces have a known purpose and interface, and reuse existing functions, from your own code or from packages, wherever one already does a step.

## 2.4 Decomposing validation blocks

A common case for decomposition is a function that opens with a long sequence of input-validation checks. When the same validation pattern repeats for multiple inputs, extract it into a helper:

``` r
# Before: repeated validation blocks inline
build_analysis_cache <- function(
    rebuild_signal, signal_files, signal_dir,
    rebuild_finance, finance_files, finance_dir,
    ...) {
  if (rebuild_signal && length(signal_files) == 0L) {
    cli::cli_abort(c(
      "Cannot rebuild Signal source data.",
      "x" = "No raw files found in {.path {signal_dir}}.",
      "i" = "Use {.val auto} to reuse an existing RDS."
    ))
  }
  if (rebuild_finance && length(finance_files) == 0L) {
    cli::cli_abort(c(
      "Cannot rebuild finance source data.",
      "x" = "No raw files found in {.path {finance_dir}}.",
      "i" = "Use {.val auto} to reuse an existing RDS."
    ))
  }
  # ... same pattern for mapping, then more for cached-RDS checks ...
}

# After: extract the repeated pattern into a helper
validate_source_rebuild <- function(
    rebuild,
    source_files,
    label,
    search_path,
    call = rlang::caller_env()) {
  if (!rebuild || length(source_files) > 0L) return(invisible(NULL))
  cli::cli_abort(
    c(
      "Cannot rebuild {label} source data.",
      "x" = "No raw {label} files were found in {.path {search_path}}.",
      "i" = "Use {.val auto} to reuse an existing source RDS."
    ),
    call = call
  )
}

build_analysis_cache <- function(
    rebuild_signal, signal_files, signal_dir,
    rebuild_finance, finance_files, finance_dir,
    rebuild_mapping, mapping_files, s_drive_path,
    ...) {
  validate_source_rebuild(rebuild_signal, signal_files, "Signal", signal_dir)
  validate_source_rebuild(rebuild_finance, finance_files, "finance", finance_dir)
  validate_source_rebuild(rebuild_mapping, mapping_files, "mapping", s_drive_path)
  # ... main logic is now immediately visible
}
```

Benefits of this pattern:

- The main function reads as a workflow outline rather than a wall of `if`/`cli_abort` blocks.
- Each validation rule is defined once and tested once.
- Adding a new data source requires one new call, not a copy-pasted block.
- Error message formatting stays consistent across all sources.

Place each extracted helper in its own file ([Section 3](#sec-one-function-per-file)), not above or below the caller in the same file.

## 2.5 Examples borrowed from package PRs

In [`UCD-SERG/rpt` PR \#100](https://github.com/UCD-SERG/rpt/pull/100), a top-level function was updated to call dedicated helpers, with helper logic split into separate files. The workflow moved from “do everything in one function” toward a clearer sequence of validation, cleaning, calculation, and formatting steps. This made the top-level function easier to read, while isolating validation and formatting details in reusable units.

In [`UCD-SERG/shigella` PR \#11](https://github.com/UCD-SERG/shigella/pull/11), focused analysis functions were added in separate files, moving away from larger script-style helpers toward single-purpose, testable package functions.

## 2.6 Related references

For background and related ideas, see [Modular design](#sec-modular-design), [Code refactoring](https://en.wikipedia.org/wiki/Code_refactoring), and [Functional decomposition](https://en.wikipedia.org/wiki/Functional_decomposition).

# 3 One function per file

Give each function its own file rather than bundling multiple functions into one file. This applies to exported functions, internal helpers, and test helpers alike — the only exception is a trivial two-line wrapper that is inseparable from its caller.

## 3.1 R packages

Under `R/`, name the file after the function it contains: `simulate_data()` lives in `R/simulate_data.R`. A private helper that is more than a two-liner still gets its own file, named after the helper, even if only one caller uses it.

## 3.2 Reasons for the rule

A file with one function is easier to find, easier to diff (a change to one function does not sit inside an unrelated grep hit for a different one), and matches how `git blame` and code-review tools attribute changes. Bundling unrelated functions into one file — because they were added in the same PR, or because an existing file happened to be open — accumulates unrelated concerns over time.

## 3.3 Adding to an existing multi-function file

When adding a function to a file that already holds others (common in older code that predates this convention), put the **new** function in its own file so at least new code follows the convention going forward. Splitting every pre-existing function out is a separate, larger refactor.

## 3.4 Relationship to function decomposition

When decomposing a large function ([Section 2](#sec-function-decomposition)), place each extracted helper in its own file rather than above or below the caller in the same file. The caller file then contains only the orchestration function, and each helper is independently findable and testable.

# 4 Function length limits

Function length matters because very long functions can hide workflow intent, increase maintenance burden, and make targeted testing harder. The sources below combine community discussions (opinion-based) with a formal complexity reference. Use the community links for examples of practitioner viewpoints, and the complexity reference for a formal metric.

Sources:

- [Reddit (r/learnprogramming)](https://www.reddit.com/r/learnprogramming/comments/47avb5/one_long_function_2001000_lines_of_codes_or_one/): February 2016 community thread asking whether one long function or many smaller functions is preferable.
- [SoloLearn discussion](https://www.sololearn.com/en/Discuss/1278705/optimal-number-of-lines-of-code-of-functions): commenters describe different line-count conventions (including 20-line and 100-line limits) and discuss readability and testability tradeoffs.
- [Stack Overflow: “When is a function too long?”](https://stackoverflow.com/questions/475675/when-is-a-function-too-long) and [Software Engineering Stack Exchange: “What is the ideal length of a method for you?”](https://softwareengineering.stackexchange.com/questions/133404/what-is-the-ideal-length-of-a-method-for-you): older Q&A threads (September 2008 and February 2012, respectively) focused on practical criteria for deciding when to split methods.
- [Cyclomatic complexity](https://en.wikipedia.org/wiki/Cyclomatic_complexity): defines complexity by counting independent execution paths/decision points; this reinforces that branching complexity is often a better risk indicator than raw line count alone.

Synthesizing these viewpoints for research code yields the following practical rules:

1.  Use `<150` lines as a provisional heuristic trigger to reassess decomposition, not a hard constraint.
2.  Prefer single-purpose functions with clear names and contracts.
3.  Watch decision complexity (branching and nesting), not only length.
4.  Decompose when the top-level story is hard to follow or hard to test.

# 5 Keep It Short and Simple (KISS)

The [KISS principle](https://en.wikipedia.org/wiki/KISS_principle) — “Keep It Short and Simple” — says that most systems work best when they are kept simple, so unnecessary complexity should be avoided rather than managed. A blunter phrasing — the one aircraft engineer Kelly Johnson actually coined at the Lockheed Skunk Works — is “keep it simple, stupid”: his standing challenge was that his team’s aircraft must be repairable by an average mechanic in the field with only a handful of common tools.

The principle carries directly into software development: code is read, debugged, and modified far more often than it is written, and it is usually maintained by someone with less context than the original author had — often your own future self.

Rationales for keeping code short and simple:

- **Fewer bugs.** Less code and simpler control flow leave fewer places for defects to hide and make the remaining logic easier to reason about.
- **Easier review.** A reviewer can hold a short, single-purpose function in their head; they cannot do that with a sprawling one.
- **Cheaper maintenance.** Simple code can be modified confidently; complex code makes every change risky and slow.
- **Faster onboarding.** New team members become productive sooner when the codebase does things the plain, expected way.

Simplicity is not an excuse to drop requirements: the goal is the simplest solution that still does the whole job, not a simpler job. The preceding sections on function decomposition and function length limits, and the guidance on [avoiding deep nesting](../chapters/coding-style.llms.md#sec-avoid-nesting), are concrete applications of this principle.

# 6 Defense in Depth

**Defense in depth** is the practice of protecting an important guarantee with several independent layers, so that when one layer fails, another still catches the problem. The name comes from security engineering, where a system is protected by multiple countermeasures rather than a single wall. Reason ([2000](#ref-reason2000human)) described the same idea for accidents in complex systems as the “Swiss cheese” model: each defense has holes, like a slice of Swiss cheese, and an accident happens only when the holes in every layer line up. Adding a layer does not remove the holes in the others; it makes it less likely that a problem passes through all of them.

In research software, the guarantees worth layering include:

- that results can be reproduced from the code and data;
- that code merged to the main branch passes its tests;
- that private data never reaches a public repository.

Each of these can be guarded by several layers:

- **Prevention** before the mistake, such as a type or argument check, or a pre-commit hook.
- **Detection** soon after it, such as a test or a lint check that runs on every push.
- **Review**, in which a person or a separate tool reads the change.
- **Recovery** after it, such as version control, which lets you revert a bad change.

## 6.1 Make the layers independent

Layers protect only if they do not fail for the same reason. Two checks that run the same script, read the same configuration, or depend on the same service fail together, and count as one layer. Prefer layers that differ in mechanism (a test, a linter, a reviewer), in timing (before a commit, in CI, at review), and in who or what operates them.

## 6.2 Test each layer on its own

A layer that fails silently is worse than no layer, because it makes the guarantee look protected when it is not. Test each layer separately from the others: give it an input it must catch, and confirm that it does. For example, to test a linter in CI, push a branch with a deliberate violation and confirm that the check fails. Do this when the check is first added and again whenever it changes, since a configuration error often turns a check into one that always passes.

A check that reports success should also show that it ran. A check that finds nothing because it inspected nothing (an empty file list, a wrong path, a skipped step) looks the same as a check that found nothing wrong. Have each layer fail, or say so loudly, when it has nothing to check, in keeping with the principle of failing fast (see [Assertions and Input Validation](../chapters/coding-style.llms.md#sec-assertions-input-validation)).

## 6.3 Layers have a cost

Each layer costs time to build, maintain and wait for, and several layers guarding a trivial guarantee are over-engineered (see [KISS](#sec-kiss)). Reserve defense in depth for guarantees whose failure is costly or hard to notice, such as a wrong result in a published analysis.

The [Preventing Repeated Mistakes](../chapters/repeated-mistakes.llms.md) page covers what to ask about a defense besides its depth.

# 7 Decomposing Code Chunks in Quarto Documents

A Quarto document should read as narrative plus orchestration: each code chunk calls documented functions and displays their results, and the surrounding prose carries the analysis story. Complex logic belongs in named functions, not inline in chunks.

When a chunk grows into substantial logic — a multi-step data manipulation, a function defined inline, a non-trivial transformation, or the same block copied across chunks — extract that logic into a function and have the chunk call it. Following the function-decomposition ([Section 2](#sec-function-decomposition)), one-function-per-file ([Section 3](#sec-one-function-per-file)), and length-limit ([Section 4](#sec-function-length-limits)) principles, give the function its own file under `R/`, with full [`{roxygen2}`](https://roxygen2.r-lib.org/) documentation, the same way any other package function is written. The chunk then shrinks to a call plus whatever narrative or display wraps it.

Why this matters: a function can be unit-tested, reused across chunks and analyses, and documented; inline chunk code can be none of these. Keeping logic inline also buries the analysis narrative under implementation detail, and duplicates code that should have one home.

The UCD-SERG shared linter set enforces the function-definition half of this rule: `lms::function_location_linter()` (part of `lms::default_linters()`) flags a named function defined at the top level of any file outside the designated directories (`R/` and `tests/` by default), including inside a `.qmd` chunk. Loose chunk logic that was never wrapped in a function at all is not something a linter can catch, so watch for it when writing and reviewing analyses: a chunk carrying substantial inline logic is a decomposition finding, and the fix is to move the logic into `R/` and leave the chunk calling it.

Back to top

## References

Parnas, D. L. 1972. “On the Criteria to Be Used in Decomposing Systems into Modules.” *Communications of the ACM* 15 (12): 1053–58. <https://doi.org/10.1145/361598.361623>.

Reason, James. 2000. “Human Error: Models and Management.” *BMJ* 320 (7237): 768–70. <https://doi.org/10.1136/bmj.320.7237.768>.

Stevens, W. P., G. J. Myers, and L. L. Constantine. 1974. “Structured Design.” *IBM Systems Journal* 13 (2): 115–39. <https://doi.org/10.1147/sj.132.0115>.

Wickham, Hadley, and Jennifer Bryan. 2023. *R Packages*. 2nd ed. O’Reilly Media. <https://r-pkgs.org/>.

Wikipedia contributors. 2026. *SOLID — Wikipedia, the Free Encyclopedia*. <https://en.wikipedia.org/wiki/SOLID>.

Wilson, Greg, D. A. Aruliah, C. Titus Brown, et al. 2014. “Best Practices for Scientific Computing.” *PLoS Biology* 12 (1): e1001745. <https://doi.org/10.1371/journal.pbio.1001745>.

Wilson, Greg, Jennifer Bryan, Karen Cranston, Justin Kitzes, Lex Nederbragt, and Tracy K. Teal. 2017. “Good Enough Practices in Scientific Computing.” *PLOS Computational Biology* 13 (6): e1005510. <https://doi.org/10.1371/journal.pcbi.1005510>.
