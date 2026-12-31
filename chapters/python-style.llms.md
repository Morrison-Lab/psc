# Python Code Style

Code

Published

Last modified: 2026-12-31 10:16:27 (PST)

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

# 3 Keeping up with Google’s guide

Google changes its guide from time to time, and the pinned commit does not move by itself. A weekly check compares the two and opens an issue with the differences. A person then decides whether to move the pin, and whether an amendment must change.

Back to top
