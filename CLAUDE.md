# Claude Code Instructions

Project guidance for Claude Code (CLI, IDE, and the GitHub Action). The same conventions apply to GitHub Copilot --- see [`.github/copilot-instructions.md`](.github/copilot-instructions.md), which is the source of truth for style.

## Project context

`psc` (Principles of Scientific Computing) is a [Quarto](https://quarto.org/) website of general-purpose coding guidance for research projects, the computing companion to [`psw`](https://github.com/Morrison-Lab/psw). Its chapters were moved, with git history, out of the [UCD-SERG Lab Manual](https://ucd-serg.github.io/lab-manual/); SERG-specific material (Slurm, onboarding, UC Davis accounts) stays there. It was created from the [`qwt`](https://github.com/Morrison-Lab/qwt) website template, so each page also renders as RevealJS slides, a PDF handout, and DOCX. Cross-page references are ordinary links (`[Heading](page.qmd#sec-id)`), because a Quarto website does not resolve `@sec-` references across pages.

Write for a general audience: these pages serve SERG and non-SERG projects alike.

## Repository layout

- `index.qmd`, `chapters/`, `appendix-*.qmd` --- Quarto source pages
- `references.qmd` --- standalone reference page; excluded from the default website
  render (`!references.qmd` in `_quarto-website.yml`), so it isn't part of the
  normal site build
- `_quarto.yml`, `_quarto-website.yml` --- Quarto project + website config
- `_extensions/` --- vendored Quarto extensions (including `code-language-labels`, which labels each code block with its language in HTML and revealjs output; vendored from [`d-morrison/code-language-labels`](https://github.com/d-morrison/code-language-labels))
- `macros/` --- git submodule for shortcode/macro definitions (see `.gitmodules`)
- `R/`, `man/`, `DESCRIPTION`, `NAMESPACE` --- the project is also a small R package
- `lms/` --- the shared `{lintr}` configuration package (moved here from the UCD-SERG lab manual); a separate R package, excluded from the root R package build by `.Rbuildignore`. See `lms/README.md` for installing and tagging it
- `references.bib` --- BibTeX bibliography
- `chapters/data/resources.yml` --- every learning resource that the pages list, one record each.
  A page prints one list with `{{< resources KEY >}}` (`chapters/data/resources.lua`).
  Add a resource there, not in a page
- `chapters/data/coverage.csv` --- which languages each topic covers.
  The home page prints it with `{{< coverage >}}` (`chapters/data/coverage.lua`),
  and the render stops when a row disagrees with the page's code blocks
- `offwhite.scss`, `theme-picker.html` --- the website's Light / Off-white / Parchment / Dark theme dropdown (`theme-picker.html` builds it, `offwhite.scss` styles the two tinted palettes).
  The choice is saved under `lds-theme`, and `mln-theme` is read as a fallback for older visits.
  It is shared with the slides and with the other sites on this origin
- `page-navigation.html` --- HTML include (`format.html.include-after-body`)
  that highlights the navbar item holding the page
  and adds floating previous/next arrows in the page margins.
  It is vendored from `Morrison-Lab/lbt` (a private repo, so not linked)
- `styles.css` --- website styling; `styles-reveal.scss`, `qwt-reveal-toggle.html` (the same four-theme dropdown for slides), and the `revealjs-*.lua` filters drive the reveal.js slide output
- `assets/images/` --- images for the pages (site pages, docs, CI/PR screenshots)
- `.github/workflows/` --- CI workflow definitions
- `.github/scripts/` --- helper scripts used by workflows
- `.github/instructions/` --- path-scoped Copilot rules that attach by file glob (see `.github/copilot-instructions.md`)
- `CONTRIBUTING.md` --- contributor guide
- `_site/`, `_freeze/`, `.quarto/` --- build artifacts (do not edit by hand)

## Style conventions

Mirrors [`.github/copilot-instructions.md`](.github/copilot-instructions.md). Key points:

- **Lists of 3+ items**: use bullet lists rather than comma-separated prose. Always leave a blank line before a markdown bullet list (especially in `.qmd` files).
- **Code chunks**: HTML output folds code by default: `_quarto-website.yml` sets `code-fold: true` (with `code-tools: true`, so readers can show all code at once), as rme does. Keep the default when the *output* (plot, table) is the point and the code is incidental. Set `#| code-fold: false` on tutorial code, short examples, code that is the main focus, and chunks where the console output is the main content.
- **R style**: respect `.lintr.R`. Run `lintr::lint_dir()` before declaring R changes done.
- **Navigation**: `_quarto-website.yml` defines a docked sidebar because `page-navigation: true` builds its previous/next links from the sidebar.
  Add each new page to both the navbar and the sidebar, in the same order.
  The include `page-navigation.html` corrects the navbar highlighting,
  so keep it in `include-after-body`.
- **Quarto chunks**: prefer chunk options as YAML-style `#|` directives, not as inline `r, opt = val` arguments.

## Working in this repo

- **Issues that state a principle**: such an issue asks for a rule in this guide and a fix to the guide's own passages, code, or figures.
  Make both, as ai-config's
  [rule on issues in a style guide](https://github.com/Morrison-Lab/ai-config/blob/main/shared/workflow/guide-issue-rule-and-fix.md)
  says.
- **Don't edit generated files**: `README.md` is built from `README.Rmd`; `_site/` and `_freeze/` are build outputs.
- **Local preview**: `quarto preview` (live reload). Full build: `quarto render`. When verifying a single edited page, render just that page (`quarto render <file>.qmd --to html`) rather than the whole site --- the `/render` command is for the full build.
- **Submodules**: `macros/` is the only git submodule (see `.gitmodules`). Run `git submodule update --init --recursive` after cloning.
- **Spell check**: words go in `inst/WORDLIST` (see `.github/workflows/check-spelling.yaml`). Update the wordlist instead of disabling the check.
  That check reads only `DESCRIPTION`, `man/`, `vignettes/`, and the Markdown files at the root.
  `check-typos.yml` covers the pages: it flags known misspellings on the lines a pull request adds.
  A word that it misreads goes in `_typos.toml`.
- **Link check**: tuned in `lychee.toml`; prefer fixing broken links over adding exceptions.
- **Other CI checks**: workflows also verify bibliography DOIs (`check-bibliography-dois.yml`) and flag non-standard characters (`check-non-standard-chars.yaml`). Fix the flagged source rather than relaxing the check.
- **Dependencies**: Dependabot auto-updates the `macros` submodule and GitHub Actions (see `.github/dependabot.yml`); don't bump those by hand unless a PR needs it.

## ai-config plugin

`.claude/settings.json` declares the `Morrison-Lab` marketplace (source:
[`Morrison-Lab/ai-config`](https://github.com/Morrison-Lab/ai-config)) and enables
its `ai-config@Morrison-Lab` plugin, along with the `posit-dev-skills` and `sembr`
marketplaces from the `qwt` template, matching
[`Morrison-Lab/qbt`](https://github.com/Morrison-Lab/qbt). Declaring is not
installing: a local session still needs `claude plugin install ai-config@Morrison-Lab`
once.

## Pull request expectations

- Keep PRs scoped --- bug fixes shouldn't smuggle in refactors.
- Write commit messages and PR descriptions explaining the *why*, not just the *what*.
- Don't bypass CI failures (spell check, link check, lint, bibliography DOIs, non-standard chars) --- fix the underlying issue.
- Don't commit `_site/` or `_freeze/` changes unless that is genuinely the intent of the PR.

## Things to avoid

- Adding new top-level dependencies (R packages, Quarto extensions) without a clear reason; keep the build lean.
- Reformatting unrelated files.
- Inventing URLs or citations --- only use sources actually present in `references.bib` or explicitly provided.

<!-- ai-config:begin (managed by Morrison-Lab/ai-config scripts/wire-repo-config.py) -->
## Cross-project agent rules (ai-config)

This repository follows the maintainer's cross-project agent rules in
[Morrison-Lab/ai-config](https://github.com/Morrison-Lab/ai-config).
If your harness has not already loaded them (Claude Code loads them through
the ai-config plugin), read
[AGENTS.md](https://github.com/Morrison-Lab/ai-config/blob/main/AGENTS.md)
before starting work, and follow it alongside this file.
This file's own instructions add to those rules, and win only where they are
more specific.
<!-- ai-config:end -->
