# Python Code Style

Code

Published

Last modified: 2027-01-01 00:07:29 (PST)

# 1 Base guide

The lab’s Python style is an amendment of [Google’s Python style guide](https://github.com/Morrison-Lab/styleguide/blob/c03dfce4e1763d032e33696d126e5af4c7de03bf/pyguide.md), read in the lab’s fork at a pinned commit. Follow that guide for everything the amendments below do not change. Google’s current wording is at [google.github.io/styleguide/pyguide.html](https://google.github.io/styleguide/pyguide.html).

# 2 Amendments

## 2.1 Linting and formatting with Ruff

[Ruff](https://docs.astral.sh/ruff/) replaces the pylint configuration and the Pyink formatter that Google’s guide mentions. It lints and formats in one tool.

- Lint settings live in the lab’s `python/ruff.toml` in the `Morrison-Lab/psc` repository. The checks use these settings by default. A repository that needs others adds a `ruff.toml` of its own at its root.
- Line length stays at 80 characters, as in Google’s guide.
- Docstrings follow Google’s format.
- Rule families are pycodestyle, pyflakes, isort, pydocstyle, pyupgrade, bugbear, comprehensions and simplify.

On each pull request, CI lints the Python lines that it adds, and fails on any finding. It reads `.py` files and the Python chunks of `.qmd` pages, in every repository that runs the lab’s shared [content checks](https://morrison-lab.github.io/gha/reference/content-checks.html).

## 2.2 No nested function calls

The lab’s [no-nested-calls rule](../chapters/coding-style.llms.md#sec-avoid-nesting) applies to Python. Give each intermediate result a name. Method chaining is fine. Ruff cannot check this rule, so a [separate check](https://morrison-lab.github.io/gha/reference/check-nested-python-calls.html) does, in the Python chunks of `.qmd` pages. Reviewers check it in `.py` files.

## 2.3 Figures with plotnine and plotly

Draw 2-D figures with [plotnine](https://plotnine.org/), a Python implementation of the grammar of graphics. Its calls mirror the lab’s `ggplot2` code, so a figure reads the same in R and in Python, and the lab’s `qnp` theme carries over. Draw 3-D figures with [plotly](https://plotly.com/python/), because plotnine draws no 3-D graphics. Do not use Matplotlib directly for figures in new code. Name every argument, including those inside `aes()`, as the [name-arguments rule](../chapters/coding-style.llms.md#sec-name-arguments) says for R. Convert existing Matplotlib figures in their own PRs, not in unrelated ones.

# 3 Rules and their checks

[Table 1](#tbl-python-rules) lists the main Python rules and what checks each one. A code such as `F401` is the name of a [Ruff rule](https://docs.astral.sh/ruff/rules/), and a letter alone is a whole family of rules. The R page has [the same kind of table](../chapters/coding-style.llms.md#tbl-rules-default) for R.

| Rule | Checked by |
|:---|:---|
| Keep lines to 80 characters | Ruff, `E501` |
| Write docstrings in Google’s format | Ruff, `D` |
| Sort and group the imports | Ruff, `I001` |
| Delete unused imports and variables | Ruff, `F401` and `F841` |
| Write type hints in the current syntax, such as `int | None` | Ruff, `UP` |
| Never use a list or dictionary as a default argument | Ruff, `B006` |
| Write a comprehension, not `list()` around a generator | Ruff, `C4` |
| Merge an `if` that holds only another `if` | Ruff, `SIM102` |
| Name a call’s result before passing it to another call | [`check-nested-python-calls`](https://morrison-lab.github.io/gha/reference/check-nested-python-calls.html) in `.qmd` pages; a reviewer in `.py` files |
| Draw 2-D figures with plotnine and 3-D figures with plotly | A reviewer |
| Name every argument | A reviewer |

Table 1: Main Python rules and what checks each one

In the Python chunks of a `.qmd` page, Ruff does not ask for docstrings or sorted imports. It also allows an unused import there, because a later chunk may use it.

# 4 Keeping up with Google’s guide

Google changes its guide from time to time, and the pinned commit does not move by itself. A weekly check compares the two and opens an issue with the differences. A person then decides whether to move the pin, and whether an amendment must change.

Back to top
