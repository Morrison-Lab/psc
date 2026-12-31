# Resources

Code

Published

Last modified: 2026-12-31 10:01:40 (PST)

This page collects learning resources for scientific computing. Several chapters keep their own resource lists, so this page points to those lists rather than repeating them:

- [R Coding Practices: Additional Resources](../chapters/coding-practices.llms.md#sec-r-resources) - books on R, R packages, Shiny, and Git for R users
- [R Coding Practices: Tidyverse](../chapters/coding-practices.llms.md#sec-tidyverse) - tidy evaluation, programming with `{dplyr}`, and a skeptical view
- [Continuous Integration](../chapters/continuous-integration.llms.md#sec-r-ci) - CI services and tools for R packages
- [Quarto](../chapters/quarto.llms.md) - Quarto documentation, templates, and `{litedown}`
- [Git and GitHub](../chapters/github.llms.md#sec-github) - GitHub Learn, the UC Davis DataLab Git sandbox, and graphical Git clients
- [Unix](../chapters/unix.llms.md#sec-unix) - shell tools, The Missing CS Quarter at UC Davis, and Stanford’s CS 104

## 1 Resources for R

- [Awesome R Package Development Tools](https://github.com/IndrajeetPatil/awesome-r-pkgtools) - curated list of tools for R package development
- [Tidyverse style guide](https://style.tidyverse.org/) - the style guide behind [R Code Style](../chapters/coding-style.llms.md)
- [Tidyverse Skeptic](https://matloff.github.io/TidyverseSkeptic/Skeptic.html) - Norm Matloff’s essay arguing that beginners should learn base R before the Tidyverse ([source](https://github.com/matloff/TidyverseSkeptic); summarized in [A Skeptical View](../chapters/coding-practices.llms.md#sec-tidyverse-skeptic))
- [Hadley Wickham’s R Style Guide](http://adv-r.had.co.nz/Style.html) - the style chapter of the first edition of *Advanced R*
- [Tidyverse data-dict](https://data-dict.tidyverse.org/) - open specification and CLI tool for creating, validating, and documenting data dictionaries in YAML format
- [`{ggview}`](https://github.com/idmn/ggview) - previews a [`{ggplot2}`](https://ggplot2.tidyverse.org/) figure at the size it will have when saved: add `canvas()` to the plot to set the dimensions, then save it at those dimensions with `save_ggplot()`
- [`{consort}`](https://adayim.github.io/consort/) - draws CONSORT diagrams, which show how many trial participants were screened, assigned, and analyzed
- [`{qs2}`](https://github.com/qsbase/qs2) - saves and reads R objects, and aims to do both quickly. It replaces the deprecated [`{qs}`](https://github.com/qsbase/qs) package, but it cannot read files that `{qs}` saved.
- [`{beepr}`](https://github.com/rasmusab/beepr) - plays a sound when you call `beep()`, so a call after a long computation tells you when the computation ends. The sound plays on the computer that runs R, so you will not hear it from a remote server.
- [`{genzplyr}`](https://github.com/hadley/genzplyr) - Hadley Wickham’s joke version of [`{dplyr}`](https://dplyr.tidyverse.org/) with slang verb names, not meant for project code
- [ArData manuals and books](https://www.ardata.fr/en/) - ArData’s guides to the R packages it develops:
  - [The flextable book](https://ardata-fr.github.io/flextable-book/) and [gallery](https://www.ardata.fr/flextable-gallery/), for formatted tables
  - [officeverse](https://ardata-fr.github.io/officeverse/), for creating Word and PowerPoint files from R
  - [The ggiraph book](https://www.ardata.fr/ggiraph-book/), for interactive `{ggplot2}` graphics

### 1.1 UC Davis DataLab workshops and tutorials

The [UC Davis DataLab](https://github.com/ucdavisdatalab) provides workshops and learning materials for data science:

- [Workshop Index](https://ucdavisdatalab.github.io/workshop_index/) - catalog of all DataLab workshops
- [R Basics Workshop](https://github.com/ucdavisdatalab/workshop_r_basics) - foundational R programming for beginners
- [Research Toolkits](https://github.com/ucdavisdatalab/research-toolkits) - guides for research tools and methods
- [Install Guides](https://ucdavisdatalab.github.io/install_guides/) - setup instructions for data science software

### 1.2 Cheat sheets

- [Data transformation with dplyr cheat sheet](https://rstudio.github.io/cheatsheets/html/data-transformation.html)
- [Data tidying with tidyr cheat sheet](https://rstudio.github.io/cheatsheets/html/tidyr.html)
- [Data visualization with ggplot2 cheat sheet](https://rstudio.github.io/cheatsheets/html/data-visualization.html)
- [data.table cheat sheet](https://s3.amazonaws.com/assets.datacamp.com/blog_assets/datatable_Cheat_Sheet_R.pdf)
- [R Markdown cheat sheet](https://rstudio.github.io/cheatsheets/html/rmarkdown.html)

## 2 Resources for Git and GitHub

- [GitHub Skills: Introduction to GitHub](https://github.com/skills/introduction-to-github) - an interactive exercise, under an hour long, on branches, commits, and pull requests

## 3 Resources for Python

- [UC Davis DataLab Python Basics Workshop](https://github.com/ucdavisdatalab/workshop_python_basics) - foundational Python programming
- [Natural Language Processing with Python](https://github.com/ucdavisdatalab/workshop_nlp_with_python) - text analysis and NLP techniques
- [Jupyter Notebooks in a Git Repository](https://mgeier.github.io/git-jupyter.html) - guide by Matthias Geier on managing Jupyter notebooks in Git repositories, including workflows for stripping cell outputs before committing and strategies for sharing executed notebooks
- [Python for Data Analysis](https://wesmckinney.com/book/) (Wes McKinney) - the third edition, free to read online, on NumPy, pandas, and preparing data for analysis
- [CodingBat](https://codingbat.com/python) (Nick Parlante) - short practice problems in Python and Java that run in the browser and give immediate feedback. They teach general programming, not data analysis.
- [Research software development modules](https://kyleniemeyer.github.io/research-software-dev-modules/) - how to package, test, document, and cite research software written in Python
- [Great Docs](https://posit-dev.github.io/great-docs/) - Posit’s documentation site generator for Python packages, which builds API reference pages from docstrings, renders the site with Quarto, and also publishes each page as Markdown for AI agents

## 4 Resources for Julia

- [UC Davis Julia Users Group Julia Basics Workshop](https://ucjug.github.io/workshop_julia_basics/) - foundational Julia programming

## 5 Resources for LaTeX and Mathematica

- [Getting Started with LaTeX](https://faculty.curgus.wwu.edu/Courses/LaTeX/Getting_Started_with_LaTeX.html) - Branko Curgus’s guide to getting started with LaTeX
- [MATH 307](https://faculty.curgus.wwu.edu/Courses/307_202610/307.html) - Branko Curgus’s course page for a Mathematica course at Western Washington University (Winter 2026)

## 6 Open science and reproducibility

- [The Open Science Manual](https://arca-dpss.github.io/manual-open-science/) - an open-source guide from the [ARCA group](https://github.com/arca-dpss) at the University of Padova covering programming good practices, version control, and reproducible workflow tools.
- [Openscapes](https://openscapes.org/) - an open science mentorship and community initiative founded by Dr. Julia Stewart Lowndes, focused on helping research groups transition to data-intensive, reproducible, and collaborative scientific practices through cohort-based Champions programs and shared open tooling.

> **NOTE:**
>
> Some links on this page are adapted from the [Resources chapter](https://jadebc.github.io/lab-manual/resources.html) of the Benjamin-Chung Lab Manual by Jade Benjamin-Chung and Kunal Mishra: the cheat sheets except the one for tidyr, the Advanced R style guide, and the introduction to GitHub.

Back to top
