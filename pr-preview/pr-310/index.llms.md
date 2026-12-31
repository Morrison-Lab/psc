# Principles of Scientific Computing

Code

Published

Last modified: 2026-12-31 15:03:51 (PST)

# Welcome

*Principles of Scientific Computing* (psc) collects practical guidance on writing, organizing, sharing, and maintaining code for research projects. It is the computing companion to [*Principles of Scientific Writing*](https://morrison-lab.github.io/psw/).

The guidance applies to any research project, whether it is a lab analysis, a course, or a software package. It covers R, Python, and Julia, and most of the principles carry over to other languages.

## What’s here

- **Writing code**: [coding style](chapters/coding-style.llms.md), [Python code style](chapters/python-style.llms.md), [coding practices](chapters/coding-practices.llms.md), [software design](chapters/software-design.llms.md), [documenting code](chapters/documenting-code.llms.md), and [testing](chapters/testing.llms.md).

- **Data and analysis**: [data files](chapters/data-files.llms.md), [the tidyverse](chapters/tidyverse.llms.md), [data masking](chapters/data-masking.llms.md), [repeated computations](chapters/iteration.llms.md), [benchmarking](chapters/benchmarking.llms.md), [working with big data](chapters/big-data.llms.md), and [analysis pipelines](chapters/pipelines.llms.md).

- **Projects**: [code repositories](chapters/code-repositories.llms.md), [reproducible environments](chapters/reproducible-environments.llms.md), [R package development](chapters/r-packages.llms.md), [r-lib packages](chapters/r-lib-packages.llms.md), and [code publication](chapters/code-publication.llms.md).

- **Collaboration**: [Git and GitHub](chapters/github.llms.md), [collaborative software development](chapters/collaborative-software-development.llms.md), [continuous integration](chapters/continuous-integration.llms.md), and [preventing repeated mistakes](chapters/repeated-mistakes.llms.md).

- **Tools**: [the Unix command line](chapters/unix.llms.md), [keyboard shortcuts](chapters/keyboard-shortcuts.llms.md), and [Quarto](chapters/quarto.llms.md).

- **Resources**: [learning resources](chapters/resources.llms.md) for R, Git, Python, Julia, and open science.

Each page is also available as RevealJS slides (`-slides.html`), a PDF handout (`-handout.pdf`), and a Word document (`.docx`).

## Languages

These pages grew out of a lab manual that used R, so most examples still use R. New pages show R, Python, and Julia side by side. An older page gains Python and Julia examples when we next revise it. [Table 1](#tbl-languages) shows what each topic offers now: “Examples” means that the linked page has code in that language, and “Guidance” means that the linked page covers the language without a code example.

| Topic | R | Python | Julia |
|:---|:---|:---|:---|
| Coding style | [Examples](chapters/coding-style.llms.md) | [Guidance](chapters/python-style.llms.md), [Examples](chapters/coding-style.llms.md) | Not yet |
| Coding practices | [Examples](chapters/coding-practices.llms.md) | Not yet | Not yet |
| Software design | [Examples](chapters/software-design.llms.md) | [Examples](chapters/software-design.llms.md) | Not yet |
| Documenting code | [Examples](chapters/documenting-code.llms.md) | Not yet | Not yet |
| Package development | [Examples](chapters/r-packages.llms.md) | Not yet | Not yet |
| Repeated computations | [Examples](chapters/iteration.llms.md) | Not yet | Not yet |
| Benchmarking | [Examples](chapters/benchmarking.llms.md) | Not yet | Not yet |
| Reading and saving data | [Examples](chapters/data-files.llms.md) | Not yet | Not yet |
| Testing | [Examples](chapters/testing.llms.md) | [Examples](chapters/testing.llms.md) | [Examples](chapters/testing.llms.md) |
| Big data | [Examples](chapters/big-data.llms.md) | [Examples](chapters/big-data.llms.md) | [Examples](chapters/big-data.llms.md) |
| Analysis pipelines | [Examples](chapters/pipelines.llms.md) | [Examples](chapters/pipelines.llms.md) | [Examples](chapters/pipelines.llms.md) |
| Code repositories | [Examples](chapters/code-repositories.llms.md) | Not yet | Not yet |
| Reproducible environments | [Guidance](chapters/reproducible-environments.llms.md) | Not yet | Not yet |
| Code publication | [Examples](chapters/code-publication.llms.md) | Not yet | Not yet |
| Continuous integration | [Examples](chapters/continuous-integration.llms.md) | Not yet | Not yet |

Table 1: What each topic offers in each language

Some pages are not in the table:

- The page on [data masking](chapters/data-masking.llms.md) is about a feature of R.
- The page on [the tidyverse](chapters/tidyverse.llms.md) is about a group of R packages.
- The page on [r-lib packages](chapters/r-lib-packages.llms.md) lists R packages.
- The pages about Git, collaboration, preventing mistakes, Unix, keyboard shortcuts, and Quarto give mostly the same advice for every language.
- The [resources](chapters/resources.llms.md) page lists books, courses, and other material, not guidance of its own.

## Related guides

- [*Principles of Scientific Writing*](https://morrison-lab.github.io/psw/) covers writing about research and statistical analysis.

- [*Working with AI*](https://morrison-lab.github.io/wai/) covers AI coding assistants and agent-driven pull requests.

- The [UCD-SERG lab manual](https://ucd-serg.github.io/lab-manual/) covers policies and resources specific to the UC Davis Seroepidemiology Research Group, such as computing clusters, onboarding, and communication.

## Origin

These chapters began in the [UCD-SERG lab manual](https://ucd-serg.github.io/lab-manual/) and moved here, with their history, so that they can serve projects outside that group.

The UCD-SERG lab manual is a fork of the [Benjamin-Chung Lab Manual](https://jadebc.github.io/lab-manual/index.html), and many of these chapters keep text from the Benjamin-Chung manual. We are grateful to Jade Benjamin-Chung and that manual’s other original contributors, Kunal Mishra, Stephanie Djajadi, Nolan Pokpongkiat, Anna Nguyen, Iris Tong, and Gabby Barratt Heitmann, for writing the manual and sharing it openly.

This site is built from the [qwt](https://github.com/Morrison-Lab/qwt) Quarto website template, whose structure also comes from the UCD-SERG lab manual.

## License

The text of this site, including the code examples on its pages, is licensed under the [Creative Commons Attribution-NonCommercial 4.0 International License (CC BY-NC 4.0)](https://creativecommons.org/licenses/by-nc/4.0/), the license that the UCD-SERG lab manual and the Benjamin-Chung Lab Manual state on their home pages. Reuse of that text must credit the authors named under Origin above.

The rest of the repository’s code, such as its R package, scripts, and workflows, is licensed under the MIT License; see [`LICENSE`](https://github.com/Morrison-Lab/psc/blob/main/LICENSE). Quarto extensions copied into `_extensions/` keep their own licenses.

Back to top
