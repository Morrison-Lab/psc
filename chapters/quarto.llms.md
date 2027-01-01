# Quarto

Code

Published

Last modified: 2027-01-01 06:56:00 (PST)

## 1 Introduction

[Quarto](https://quarto.org/) is an open-source scientific and technical publishing system that allows you to create documents, books, websites, presentations, and more. Quarto provides a unified authoring framework for data science, combining your code, its results, and your prose. Quarto documents are fully reproducible and support dozens of output formats, like PDFs, Word files, presentations, and more.

Quarto files are designed to be used in three ways:

1.  **For communicating to decision-makers,** who want to focus on the conclusions, not the code behind the analysis.

2.  **For collaborating with other data scientists** (including future you!), who are interested in both your conclusions, and how you reached them (i.e., the code).

3.  **As an environment in which to do data science,** as a modern-day lab notebook where you can capture not only what you did, but also what you were thinking.

### 1.1 Key Features

**Multi-format Output:** Quarto documents can be rendered into HTML, PDF, MS Word, ePub, PowerPoint, Revealjs presentations, dashboards, websites, and books from a single source file. This allows authors to maintain one document but publish it in multiple formats without rewriting content.

**Rich Markdown Authoring:** Content is created in markdown, with support for figures, tables, equations (LaTeX), citations, cross-references, and advanced layout features like tabs, callouts, and panels.

**Embedded Executable Code:** Integrate code chunks (R, Python, Julia, Observable JS) that can be executed and the results rendered directly in the document. This allows for dynamic results, data analysis, plots, and reproducible research workflows.

**Interactivity:** Add interactive components such as widgets, tab sets, and collapsible sections for richer communication with readers.

**Customization:** Extensive theming and styling options, including custom CSS and advanced layout controls for polished, publication-quality output.

**Project Management:** Organize large projects and integrate with version control tools like Git. Use Quarto projects to group related documents, manage dependencies, and orchestrate rendering.

### 1.2 Why Quarto?

Quarto is the successor to R Markdown. Quarto runs Python and Julia as well as R, and it replaces the add-on packages that R Markdown needed for books, websites, and slides ([Wickham et al. 2023](#ref-wickham2023r4ds), ch. 28).

### 1.3 Quarto Files and Jupyter Notebooks

A [Jupyter](https://jupyter.org/) notebook (`.ipynb` file) holds prose, blocks of code called cells, and the results of the code. A Quarto file (`.qmd`) holds only the prose and the code, and the results go in the document that Quarto renders from it.

Notebooks work well for a first look at a dataset or for learning a language, because each result appears right under the code that made it. The results also stay in the file, so a reader can see them without running anything.

Notebooks cause problems in longer projects:

- **You can run the cells in any order.** A result on the page can depend on a cell that you later changed or deleted, so another person may not be able to get it again.
- **The file is hard to compare in Git.** An `.ipynb` file stores the code and the results together in [JSON](https://nbformat.readthedocs.io/en/latest/format_description.html), so a pull request mixes the changes to the code with the changes to the output.

In either format, code inside the document is hard to test or reuse. Put longer code in [functions](../chapters/software-design.llms.md#sec-function-decomposition) in separate files.

Yihui Xie’s essay [The First Notebook War](https://yihui.org/en/2018/09/notebook-war/) discusses more arguments for and against notebooks.

For work that you will share or keep, we recommend a `.qmd` file. A pull request shows its changes line by line, without the output, and by default Quarto runs all of its code in order each time you render it. With a `.qmd` file, you must render the file to see the results.

If your project does use Jupyter notebooks:

- Before you share one, restart the kernel (the process that runs the code) and run all the cells in order.
- If you render one with Quarto, add `--execute`. By default, Quarto [does not run the code](https://quarto.org/docs/projects/code-execution.html) in an `.ipynb` file and shows the saved results.
- Compare versions with a tool that understands notebooks, such as [`nbdime`](https://nbdime.readthedocs.io/).
- Follow a guide to [keeping notebooks in Git](../chapters/resources.llms.md#sec-resources-python).
- To switch to Quarto, run [`quarto convert notebook.ipynb`](https://quarto.org/docs/tools/jupyter-lab.html). The new `.qmd` file has the text and the code but not the results, so keep the notebook until you have rendered the new file.

### 1.4 Getting Started

To get started with Quarto:

- **Installation:** Quarto CLI is included with RStudio, so if you have a recent version of RStudio, you already have Quarto. Otherwise, visit <https://quarto.org/docs/get-started/>

- **Documentation:** The official Quarto documentation is available at <https://quarto.org/docs/guide/>

- **R4DS Chapter:** For an excellent introduction to using Quarto with R, see the [Quarto chapter in R for Data Science](https://r4ds.hadley.nz/quarto.html) ([Wickham et al. 2023](#ref-wickham2023r4ds))

## 2 Quarto Basics

A Quarto document is a plain text file with the extension `.qmd`. It contains three important types of content:

1.  An (optional) **YAML header** surrounded by `---`s
2.  **Chunks** of code surrounded by ```` ``` ````
3.  Text mixed with simple text formatting like `# heading` and `_italics_`

### 2.1 Creating a New Quarto Document

In RStudio, create a new Quarto document using **File \> New File \> Quarto Document…** in the menu bar. RStudio will launch a wizard that you can use to pre-populate your file with useful content that reminds you how the key features of Quarto work.

### 2.2 Visual vs. Source Editor

RStudio provides two ways to edit Quarto documents:

**Visual Editor:** The Visual editor provides a [WYSIWYM](https://en.wikipedia.org/wiki/WYSIWYM) interface for authoring Quarto documents. If you’re new to computational documents but have experience using tools like Google Docs or MS Word, the visual editor is the easiest way to get started. In the visual editor you can use the buttons on the menu bar to insert images, tables, cross-references, etc., or you can use the catch-all ⌘ + / or Ctrl + / shortcut to insert just about anything.

**Source Editor:** The source editor allows you to edit the raw markdown and code. While the visual editor will feel familiar to those with experience in word processors, the source editor will feel familiar to those with experience writing R scripts or R Markdown documents. The source editor can also be useful for debugging any Quarto syntax errors since it’s often easier to catch these in plain text.

You can switch between the visual and source editors at any time using the toggle in the top-left of the editor pane.

### 2.3 Rendering Documents

To produce a complete report containing all text, code, and results:

- Click **“Render”** in RStudio, or
- Press **Cmd/Ctrl + Shift + K**, or
- Use `quarto::quarto_render("document.qmd")` in R, or
- Use `quarto render document.qmd` in the terminal

When you render the document, Quarto sends the `.qmd` file to **knitr**, which executes all of the code chunks and creates a new markdown (`.md`) document which includes the code and its output. The markdown file generated by knitr is then processed by **pandoc**, which is responsible for creating the finished file in your chosen format (HTML, PDF, Word, etc.).

### 2.4 Code Chunks

To run code inside a Quarto document, you need to insert a chunk. There are three ways to do so:

1.  The keyboard shortcut **Cmd + Option + I** / **Ctrl + Alt + I**
2.  The **“Insert”** button icon in the editor toolbar
3.  By manually typing the chunk delimiters ```` ```{r} ```` and ```` ``` ````

Chunks can be given an optional label and various chunk options:

```` markdown
```{r}
#| label: simple-addition
#| echo: false
1 + 1
```
````

Common chunk options include:

- `#| label:` - give the chunk a name
- `#| echo: false` - hide the code but show the output
- `#| code-fold: true` - allow readers to toggle code visibility (useful when output is more important to the narrative than the code)
- `#| eval: false` - show the code but don’t run it
- `#| include: false` - run the code but hide both code and output
- `#| warning: false` - hide warnings
- `#| message: false` - hide messages

Use `code-fold: true` for chunks where the output is important to the narrative and not the code used to produce it. This allows interested readers to expand and view the code while keeping the document focused on results.

### 2.5 Format-Specific Settings

When rendering to multiple output formats (HTML, PDF, DOCX, EPUB), you may want different chunk options or behavior for different formats. Use `knitr::pandoc_to()` with `if ()` statements to detect the output format and set format-specific settings.

**Example: Different figure sizes for different formats**

```` markdown
```{r}
#| label: example-plot
#| fig-width: !expr if (knitr::pandoc_to("html")) 8 else 6
#| fig-height: !expr if (knitr::pandoc_to("html")) 6 else 4

plot(1:10)
```
````

**Example: Conditional code execution based on format**

```` markdown
```{r}
if (knitr::pandoc_to("docx")) {
  # DOCX-specific code
  knitr::kable(data, format = "simple")
} else if (knitr::pandoc_to("html")) {
  # HTML-specific code
  knitr::kable(data, format = "html")
} else {
  # PDF or other formats
  knitr::kable(data, format = "latex")
}
```
````

Common format detection patterns:

- `knitr::pandoc_to("html")` - returns `TRUE` for HTML output
- `knitr::pandoc_to("latex")` - returns `TRUE` for PDF output
- `knitr::pandoc_to("docx")` - returns `TRUE` for Word output
- `knitr::pandoc_to("epub")` - returns `TRUE` for EPUB output

This technique is particularly useful when you need to:

- Adjust figure dimensions for different page sizes
- Use different table formatting for different outputs
- Include or exclude content based on output format
- Set format-specific styling or options

### 2.6 Text Formatting

Quarto uses Pandoc’s markdown for text formatting:

- `*italic*` or `_italic_` produces *italic* text
- `**bold**` or `__bold__` produces **bold** text
- `` `code` `` produces `code` formatting
- `# Heading 1`, `## Heading 2`, `### Heading 3` for headings
- Bullet lists start with `-` or `*`
- Numbered lists start with `1.`, `2.`, etc.
- `[link text](url)` creates hyperlinks
- `![alt text](image.png)` inserts images

**Important:** Always include a blank line before bullet lists and numbered lists in markdown and Quarto documents.

For more details on using Quarto for writing and analysis, see the [Quarto chapter in R for Data Science](https://r4ds.hadley.nz/quarto.html) ([Wickham et al. 2023](#ref-wickham2023r4ds)).

## 3 Building Quarto Books

Quarto books let you author entire books (or course notes, manuals, dissertations, etc.) in markdown. Quarto books are ideal for documentation, tutorials, lab manuals, and other long-form content.

### 3.1 Creating a Quarto Book

**Starting from a template (recommended):**

Using a template is the fastest way to get started with a Quarto book, as it provides pre-configured settings, example content, and GitHub Actions workflows for automated deployment:

1.  **Quarto Book Template (`qbt`)** - our recommended template, with pre-configured settings and CI:
    - Repository: <https://github.com/Morrison-Lab/qbt>
    - Click “Use this template” → “Create a new repository” on GitHub
    - Clone your new repository and start editing
    - Includes GitHub Actions for automatic deployment to GitHub Pages
2.  **Coatless Tutorials Quarto Book Template** - Another template with helpful examples:
    - Repository: <https://github.com/coatless-tutorials/quarto-book-template>
    - Includes examples of common Quarto book features
3.  **DataLab Quarto Template** - Template from the UC Davis DataLab and Davis R Users Group:
    - Repository: <https://github.com/d-rug/datalab_template_quarto>
    - Provides a starting point for DataLab workshop materials and tutorials

While these templates jumpstart your project with up-to-date configuration and workflow files, you should still come up to speed on what all the config files do (particularly `_quarto.yml` and any GitHub Actions workflows) so you can modify and debug them as needed. The templates serve as central locations for the most current versions of these files and best practices.

**Starting from scratch:**

If you prefer to start from scratch, you can create a new Quarto book project using the Quarto CLI:

``` bash
# Create a new Quarto book project
quarto create project book mybook
cd mybook
```

This will create a basic book structure with:

- `_quarto.yml` - configuration file for your book
- `index.qmd` - the home page / preface
- Sample chapter files
- `references.qmd` - bibliography/references page

### 3.2 Building and Previewing

Once you have a Quarto book project, you can build and preview it:

``` bash
# Render the entire book
quarto render

# Preview with live reload (recommended during development)
quarto preview
```

The `quarto preview` command starts a local web server and automatically refreshes the preview whenever you save changes to your files.

### 3.3 Book Structure

A typical Quarto book is organized as follows:

**`_quarto.yml`:** The main configuration file that defines:

- Book metadata (title, author, date)
- Chapter order
- Output formats (HTML, PDF, ePub, etc.)
- Styling and theme
- Navigation options

**Chapter files:** Individual `.qmd` files for each chapter. These are listed in the `chapters` section of `_quarto.yml`.

**Parts:** You can organize chapters into parts for better structure:

``` yaml
book:
  chapters:
    - index.qmd
    - part: "Getting Started"
      chapters:
        - intro.qmd
        - basics.qmd
    - part: "Advanced Topics"
      chapters:
        - advanced.qmd
```

### 3.4 Book Features

Quarto books support many advanced features:

**Cross-references:** Reference figures, tables, equations, and sections throughout your book:

``` markdown
See @fig-plot for details.
As shown in @tbl-results.
Refer to @sec-introduction.
```

**Citations:** Include a bibliography and cite sources:

``` markdown
According to @smith2020, the method works well.
```

**Search:** Automatic full-text search in HTML output.

**Downloads:** Offer PDF, ePub, and Word versions alongside HTML.

**Navigation:** Automatic table of contents, previous/next chapter buttons, and breadcrumbs.

**Customization:** Custom themes, CSS, and templates for professional appearance.

### 3.5 Example: The UCD-SERG Lab Manual

The [UCD-SERG lab manual](https://ucd-serg.github.io/lab-manual/) is a Quarto book. You can view its source code at <https://github.com/UCD-SERG/lab-manual> to see how it structures chapters, used includes for modular content, and configured various output formats.

### 3.6 Resources

- [Quarto Books Guide](https://quarto.org/docs/books/) - comprehensive documentation for Quarto books
- [Quarto Publishing Guide](https://quarto.org/docs/publishing/) - how to publish your book online
- [R4DS Quarto chapter](https://r4ds.hadley.nz/quarto.html) ([Wickham et al. 2023](#ref-wickham2023r4ds)) - excellent introduction to Quarto

## 4 Dashboards

[Quarto dashboards](https://quarto.org/docs/dashboards/) turn a `.qmd` (or Jupyter notebook) into a data dashboard by setting `format: dashboard` in the document YAML.

Layout is driven by ordinary markdown headings, which define pages, rows, columns, and tabsets; each computational cell becomes a “card” holding a plot, table, or text. Value boxes highlight key metrics, and sidebars and toolbars hold interactive inputs.

Dashboards work with R, Python, Julia, and Observable JavaScript, and display both interactive widgets ([`{plotly}`](https://plotly.com/r/), [`{leaflet}`](https://rstudio.github.io/leaflet/), [`{htmlwidgets}`](https://www.htmlwidgets.org/)) and static graphics ([`{ggplot2}`](https://ggplot2.tidyverse.org/), `Matplotlib`).

By default a dashboard renders to static HTML, so it can be published anywhere a web page can (including GitHub Pages, like other Quarto output) with no server behind it. When server-side interactivity is genuinely needed, a [Shiny](https://shiny.posit.co/) backend can drive the dashboard, at the cost of needing a Shiny server to host it. For most research reporting, start with the static form and add Shiny only if filtering or recomputation on the reader’s side becomes necessary.

See the [dashboard examples gallery](https://quarto.org/docs/gallery/#dashboards) for layouts to copy from.

## 5 Quarto Profiles

Quarto profiles allow you to customize rendering behavior for different purposes. A profile is a named set of configuration options that can be activated when rendering. This is particularly useful when you want to render the same source files in different formats or for different audiences.

### 5.1 What are Profiles?

Profiles let you maintain multiple `_quarto.yml` configuration files in the same project. For example, you might have:

- `_quarto.yml` - default book configuration
- `_quarto-revealjs.yml` - configuration for rendering chapters as slide decks
- `_quarto-print.yml` - configuration optimized for PDF printing

### 5.2 Example: Rendering Chapters as Slides

A excellent example of using Quarto profiles comes from the [Regression Models for Epidemiology](https://d-morrison.github.io/rme/) course materials by D. Morrison.

The project includes a `_quarto-revealjs.yml` profile that allows each chapter to be compiled as a RevealJS slide deck, in addition to being part of the book.

To render a single chapter as slides:

``` bash
quarto render chapter-name.qmd --profile=revealjs
```

To render all chapters listed in the profile as slides:

``` bash
quarto render --profile=revealjs
```

### 5.3 Creating a Profile

To create a profile:

1.  Create a new YAML file named `_quarto-{profile-name}.yml`
2.  Include only the configuration options that differ from your default `_quarto.yml`
3.  Activate the profile when rendering using `--profile={profile-name}`

**Example profile structure:**

`_quarto-slides.yml`:

``` yaml
project:
  type: default
  output-dir: slides

format:
  revealjs:
    theme: serif
    slide-number: true
    preview-links: auto
```

### 5.4 Common Use Cases

**Multiple output formats:** Maintain separate configurations for web, print, and presentation versions of your content.

**Different audiences:** Create versions with or without solutions, technical details, or instructor notes.

**Development vs. production:** Use a development profile with faster rendering options during writing, and a production profile with full features for final output.

**Course materials:** Render the same content as both a reference book and lecture slides, as demonstrated in the [RME course](https://d-morrison.github.io/rme/).

### 5.5 Resources

- [Quarto Profiles Documentation](https://quarto.org/docs/projects/profiles.html)
- [RME Example](https://d-morrison.github.io/rme/) - see the source at <https://github.com/d-morrison/rme> for a working example

## 6 Advanced Features

### 6.1 Cross-References

Quarto provides a powerful cross-reference system for figures, tables, equations, and sections. Cross-references automatically number your content and create clickable links in HTML and PDF output.

**Required label prefixes:**

- Figures: `#fig-` (e.g., `#fig-workflow-diagram`)
- Tables: `#tbl-` (e.g., `#tbl-summary-stats`)
- Equations: `#eq-` (e.g., `#eq-regression-model`)
- Sections: `#sec-` (e.g., `#sec-introduction`)
- Theorems: `#thm-`, Lemmas: `#lem-`, Corollaries: `#cor-`
- Propositions: `#prp-`, Examples: `#exm-`, Exercises: `#exr-`

**For figures (static images):**

``` markdown
![Caption text](path/to/image.png){#fig-label}
```

**For code-generated figures:**

```` markdown
```{r}
#| label: fig-plot-name
#| fig-cap: "Caption text describing the plot"

# R code to generate plot
data |>
  ggplot() +
  aes(
    x = x,
    y = y
  ) +
  geom_point()
```
````

**For tables (markdown tables):**

``` markdown
| Column 1 | Column 2 |
|----------|----------|
| Data     | Data     |

: Caption text {#tbl-label}
```

**For code-generated tables:**

```` markdown
```{r}
#| label: tbl-table-name
#| tbl-cap: "Caption text"

# R code to generate table
knitr::kable(data)
```
````

**Referencing in text:**

- Figures: `@fig-label` produces “Figure X”
- Tables: `@tbl-label` produces “Table X”
- Equations: `@eq-label` produces “Equation X”
- Sections: `@sec-label` produces “Section X”

**Benefits:**

- Automatic numbering of figures, tables, and equations
- Automatic updates when content is reordered
- Clickable cross-references in HTML and PDF output
- Consistent formatting across all output formats
- Better accessibility for screen readers

For complete details, see the [Quarto Cross-References documentation](https://quarto.org/docs/authoring/cross-references.html).

#### Write Captions in Quarto, Not in the Plot

Put a figure’s caption in the `fig-cap` chunk option. Don’t put it in the plot itself, with `ggplot2::labs(title = )` for example. Text drawn inside a plot becomes part of the image, so readers of a web page cannot search for it or select it. A caption in `fig-cap` is ordinary text on the page. Quarto prints it next to the figure’s number when the chunk also has a label that starts with `fig-`. The same goes for tables, with `tbl-cap` and a `tbl-` label.

- **Do:** write the caption in `fig-cap` or `tbl-cap`.
- **Don’t:** repeat the caption as a title inside the plot.

#### Linking Between Pages: Websites and Books

Quarto books and Quarto websites handle links between pages differently.

|  | Book | Website |
|----|----|----|
| `@sec-`, `@fig-` and `@tbl-` references to the same page | Work | Work |
| `@sec-`, `@fig-` and `@tbl-` references to another page | Work, and include the chapter number | Do not work: the page shows `?@sec-label` |
| How to link to another page | `@sec-label`, or a link | A link to the source file, such as `[Methods](methods.qmd#sec-label)` |

Table 1: Links between pages in Quarto books and websites

A website that refers to a section on another page still renders, so the mistake can go unnoticed. After you move a section to another page, look for the warning “Unable to resolve crossref” in the render output, or for `?@` on the pages.

In a link, name the source file (`methods.qmd`) and not the output file (`methods.html`). In web pages and slides, Quarto changes it to the output page, and the link still works if you later turn the website into a book. In a website’s Word and PDF files, Quarto leaves the link as you wrote it, so it does not work there. If readers will use those files, link to the full web address instead.

This site is a Quarto website, so its pages refer to each other with ordinary links.

For more details, see the Quarto documentation on [links in websites](https://quarto.org/docs/websites/#linking) and [cross-references in books](https://quarto.org/docs/books/book-crossrefs.html).

### 6.2 Citing Sources

List your references in a BibTeX file, name that file in the `bibliography` option, and cite each source by its key. Quarto uses Pandoc’s citation syntax:

| You write                     | An author-date style shows |
|-------------------------------|----------------------------|
| `[@smith2020]`                | (Smith 2020)               |
| `[@smith2020; @lee2021]`      | (Smith 2020; Lee 2021)     |
| `[see @smith2020, pp. 33-35]` | (see Smith 2020, 33–35)    |
| `[-@smith2020]`               | \(2020\)                   |
| `@smith2020`                  | Smith (2020)               |
| `@smith2020 [p. 33]`          | Smith (2020, 33)           |

Table 2: Pandoc citation syntax

Use the form without brackets when the author is part of your sentence, and `[-@key]` when you have already named the author. For the full rules, see [Citation syntax](https://pandoc.org/MANUAL.html#citation-syntax) in the Pandoc manual.

### 6.3 Sharing Options Across a Folder

To give every document in one folder the same options, put them in a file called `_metadata.yml` in that folder. It takes the same options as a document’s YAML header. For example, this file folds the code on every page in `analyses/`:

``` yaml
# analyses/_metadata.yml
format:
  html:
    code-fold: true
```

Quarto combines the options from three places: the project’s `_quarto.yml`, the folder’s `_metadata.yml`, and the document’s own header.

- When two of them set the same option, the document wins over the folder, and the folder wins over the project.
- Lists, such as `bibliography`, are joined and not replaced.

For more details, see [Directory Metadata](https://quarto.org/docs/projects/quarto-projects.html#directory-metadata) in the Quarto documentation.

### 6.4 Highlights and Word Comments

Mark text for a co-author with a class in square brackets and braces:

``` markdown
[This sentence needs a source.]{.mark}
```

Quarto shows it highlighted in web pages, slides, Word, and PDF.

When you render to Word, you can also attach a comment:

``` markdown
[Is this the final sample size?]{.comment-start id="1" author="Your Name"}We enrolled 120 people.[]{.comment-end id="1"}
```

The text in the first brackets is the comment, and the text between the two markers is what it is attached to. Give each comment its own `id`.

Comments work only in Word. In every other format, the text of the comment appears in the body of the document, where anyone can read it. Remove your comments before you publish a web page, slides, or a PDF.

### 6.5 Using Includes for Modular Content

Quarto’s include feature allows you to decompose large documents into smaller, more manageable files. This is particularly useful for books and long documents.

**Basic syntax:**

``` markdown
{{< include path/to/file.qmd >}}
```

**Benefits:**

1.  **Better Git History:** When sections are reordered, only the main chapter file changes (moving include statements), making it immediately clear that content was reorganized rather than edited.

2.  **Easier Code Review:** Reviewers can see exactly what changed—either the organization (main file) or the content (include file).

3.  **Modular Maintenance:** Each section lives in its own file, making it easier to find and edit specific content, reuse sections across chapters, and work on different sections simultaneously without merge conflicts.

4.  **Clear Structure:** The main chapter file becomes a table of contents showing the organization at a glance.

**Recommended pattern:**

Main chapter file (e.g., `05-coding-practices.qmd`):

``` markdown
# Coding Practices

## Section Heading

{{< include coding-practices/section-name.qmd >}}

## Another Section

{{< include coding-practices/another-section.qmd >}}
```

Include files (e.g., `coding-practices/section-name.qmd`):

- Stored in a subdirectory matching the chapter name
- Contains only the content for that section (no heading)
- The heading stays in the main chapter file
- Named descriptively using kebab-case

**Note:** The heading must be in the main file, followed by a blank line, then the include statement. This keeps the document structure clear in the main file.

For more details, see the [Quarto Includes documentation](https://quarto.org/docs/authoring/includes.html).

### 6.6 Including External Code Files

When embedding raw source code from external files without executing them, the [`include-code-files`](https://github.com/quarto-ext/include-code-files) extension provides a filter to include code directly into fenced code blocks with syntax highlighting and line or snippet selection.

**Installation:**

``` bash
quarto add quarto-ext/include-code-files
```

Add the filter to your document or `_quarto.yml`:

``` yaml
filters:
  - include-code-files
```

**Usage:**

```` markdown
```{.r include="path/to/script.R"}
```
````

**Key capabilities:**

- Embed external scripts directly without copy-pasting
- Slice specific line ranges (e.g., `start-line=10 end-line=25`)
- Include labeled snippets (e.g., `snippet="main"`)
- Keep documentation in sync with working standalone script files

## 7 Mermaid Diagrams

Mermaid diagrams are a powerful tool for creating flowcharts, sequence diagrams, state diagrams, and other visualizations directly in your Quarto documents using text-based syntax. While mermaid diagrams work well in HTML output, they have significant limitations when rendering to DOCX (Word) and PDF formats as of early 2026.

### 7.1 Creating Mermaid Diagrams

Mermaid diagrams are created using fenced code blocks with the `mermaid` language tag:

```` markdown
```{mermaid}
flowchart LR
  A[Start] --> B{Decision}
  B -->|Yes| C[Result 1]
  B -->|No| D[Result 2]
```
````

This creates a simple flowchart that renders beautifully in HTML output.

### 7.2 Known Issues with DOCX and PDF Output

**As of early 2026, rendering mermaid diagrams to DOCX or PDF formats in Quarto is unreliable and problematic.** These issues are well-documented in the Quarto community and stem from the underlying tooling used to convert diagrams to images.

#### Rendering Failures and Hangs

When rendering documents with mermaid diagrams to DOCX format, you may experience:

- **Indefinite hangs:** Quarto may hang indefinitely during rendering, leaving orphaned Chrome/Edge browser processes running ([Gewerd-Strauss 2023](#ref-quarto-dev-discussions-6085))
- **Complete rendering failures:** The rendering process may fail entirely with errors
- **Missing diagrams:** The document may render successfully but with missing diagrams ([“Quarto Cannot Render Mermaid or Dot Images to Docx and Pdf Formats” 2023](#ref-quarto-dev-issues-3809))

These issues occur because Quarto relies on headless browser engines (Chrome or Edge via Puppeteer) to convert mermaid diagrams to images for inclusion in DOCX and PDF outputs. The browser integration can fail or hang, particularly when running in automated environments or when multiple diagrams are present.

#### Image Quality Issues

Even when rendering succeeds, mermaid diagrams in DOCX and PDF output often suffer from:

- **Small or blurry images:** Diagrams appear rasterized at low resolution
- **Incorrect sizing:** Diagrams may not respect sizing options specified in the document

### 7.3 Recommended Workarounds

Given these limitations, we recommend the following approaches when you need DOCX or PDF output:

#### 1. Manual Export and Embedding (Most Reliable)

The most robust workflow is to:

1.  First render your mermaid diagrams to HTML
2.  Export them as PNG or SVG images manually using:
    - Browser developer tools (save rendered diagram)
    - Online mermaid editors (e.g., <https://mermaid.live/>)
    - Mermaid CLI tools
3.  Include the exported images in your Quarto document using standard markdown syntax

**Example:**

``` markdown
![Workflow diagram description](assets/images/workflow-diagram.png){#fig-workflow}
```

This approach guarantees compatibility with all output formats and gives you full control over image quality.

#### 2. Conditional Content for Different Formats

Use Quarto’s conditional content features to show different content based on output format:

```` markdown
::: {.content-visible when-format="html"}
```{mermaid}
flowchart LR
  A[Start] --> B[End]
```
:::

::: {.content-visible unless-format="html"}
![Workflow diagram](assets/images/workflow-diagram.png)
:::
````

This shows the live mermaid diagram in HTML output and a static image in DOCX/PDF outputs.

#### 3. Ensure Chromium is Installed (Partial Solution)

If you want to attempt rendering mermaid diagrams to DOCX, ensure you have Chrome or Edge installed. You can install Chromium via Quarto:

``` bash
quarto tools install chromium
```

However, this does not guarantee successful rendering and may still result in hangs or failures.

#### 4. Prefer HTML Output When Possible

When creating documentation that includes mermaid diagrams, prefer HTML as your primary output format. HTML rendering of mermaid diagrams is fast, reliable, and produces high-quality interactive diagrams.

If DOCX output is required for collaboration or submission, use one of the workarounds above.

### 7.4 Real-World Example

In [UCD-SERG/rpt PR \#70](https://github.com/UCD-SERG/rpt/pull/70), the maintainers removed mermaid diagrams from package vignettes specifically because they were incompatible with DOCX output. This demonstrates the practical impact of these limitations in production workflows.

### 7.5 Future Outlook

The Quarto development team is aware of these issues and working to improve diagram rendering support. Monitor the following resources for updates:

- [Quarto CLI Issue \#3809](https://github.com/quarto-dev/quarto-cli/issues/3809) - Tracking mermaid/dot rendering to DOCX/PDF
- [Quarto Discussion \#6085](https://github.com/orgs/quarto-dev/discussions/6085) - Mermaid rendering hangs with DOCX
- [Quarto Diagrams Documentation](https://quarto.org/docs/authoring/diagrams.html) - Official documentation on diagram rendering

Check for improvements in newer Quarto versions, but as of early 2026, manual export and embedding remains the most reliable approach for DOCX and PDF outputs.

### 7.6 Summary

**Key Takeaways:**

- Mermaid diagrams work well in HTML output but are problematic for DOCX and PDF
- Rendering failures, hangs, and quality issues are common
- For reliable DOCX/PDF output, export diagrams manually as images
- Use conditional content to show different formats based on output type
- Prefer HTML output when mermaid diagrams are important to your document

## 8 Troubleshooting

When encountering issues with Quarto, the official [Quarto Troubleshooting Guide](https://quarto.org/docs/troubleshooting/) provides comprehensive diagnostic tools and strategies. This section summarizes key troubleshooting approaches.

### 8.1 Checking Your Setup

Use `quarto check` to verify your installation and dependencies:

``` bash
quarto check
```

This command checks for:

- Quarto version and binary dependencies (Pandoc, Dart Sass, Deno, Typst)
- LaTeX installation (TinyTeX or system TeX)
- Python, Jupyter, and available kernels
- R, knitr, and rmarkdown versions
- Library paths and installed packages

See the `quarto check` output and the [official guide](https://quarto.org/docs/troubleshooting/) for the complete, authoritative list of checks.

### 8.2 Diagnostic Tools

**Enable verbose logging** to see detailed rendering information.

On Unix-like systems (macOS, Linux):

``` bash
export QUARTO_LOG_LEVEL=DEBUG
quarto render document.qmd
```

On Windows PowerShell:

``` powershell
$env:QUARTO_LOG_LEVEL="DEBUG"
quarto render document.qmd
```

Or pass at command line (all platforms):

``` bash
quarto render document.qmd --log-level debug
```

**Get stack traces** for better error messages.

On Unix-like systems (macOS, Linux):

``` bash
export QUARTO_PRINT_STACK="true"
quarto render document.qmd
```

On Windows PowerShell:

``` powershell
$env:QUARTO_PRINT_STACK="true"
quarto render document.qmd
```

**Inspect log files** for diagnostic information. Log file locations:

- **Windows:** `%LOCALAPPDATA%\quarto\logs`
- **macOS:** `~/Library/Application Support/quarto/logs`
- **Linux:** `~/.local/share/quarto/logs` (or `${XDG_DATA_HOME}/quarto/logs` if `${XDG_DATA_HOME}` is set)

### 8.3 Common Issues

**Out-of-memory errors:** When building large projects, increase memory allocation (example sets 8GB limit).

On Unix-like systems (macOS, Linux):

``` bash
export QUARTO_DENO_V8_OPTIONS="--max-old-space-size=8192"
quarto render
```

On Windows PowerShell:

``` powershell
$env:QUARTO_DENO_V8_OPTIONS="--max-old-space-size=8192"
quarto render
```

**PDF rendering issues:** If you encounter PDF rendering problems, ensure you have an up-to-date LaTeX installation, or install Quarto’s TinyTeX:

``` bash
quarto install tinytex
```

**Images are missing from a scrollable slide:** In [Reveal.js slides](https://quarto.org/docs/presentations/revealjs/), Quarto stretches an image to fill the slide when it is the only image there. On a slide with the `.scrollable` class, [the image may not appear](https://quarto.org/docs/presentations/revealjs/). Turn stretching off for the slide by adding `.nostretch`:

``` markdown
## Results {.scrollable .nostretch}
```

To turn it off for every slide, set `auto-stretch: false` under `format: revealjs:`, and add the `.r-stretch` class to each image that should fill its slide.

**A Word file opens as “Document 1”:** Word can show a message when someone opens a `.docx` file that Quarto made, and then open it as an unsaved copy named “Document 1”. Your collaborators would have to save the file again before they could keep comments or tracked changes. Before you share the file, open it in Word yourself. Use “Save As” to save it under the name you want, and send that saved file.

**Environment conflicts:** If Quarto finds the wrong R or Python installation, use `quarto check` output to verify which installation Quarto is using. For R, you can render a diagnostic document with `sessionInfo()` to compare Quarto’s environment with your interactive R session.

**Search opens when you use the browser’s find or save:** A Quarto website opens its search box on the keys in `keyboard-shortcut`, which default to `f`, `/` and `s`. Quarto’s script listens for the key being released and does not check for a modifier, so Ctrl-F or Cmd-F (find) and Ctrl-S or Cmd-S (save) open the search box as the key comes up, over the reader’s own find or save. Set the shortcut to a key that no browser command uses with a modifier, such as `/`, in `_quarto.yml`:

``` yaml
website:
  search:
    keyboard-shortcut: ["/"]
```

- **Do:** list in `keyboard-shortcut` only keys that no browser command uses with Ctrl or Cmd.
- **Don’t:** leave the default, or add `f` or `s` back.

The `check-search-shortcut` check in [`gha`](https://github.com/Morrison-Lab/gha/tree/main/check-search-shortcut) fails a site whose search opens on these keys.

### 8.4 Fix Build Problems at the Cause

When a build gives the wrong output, it is tempting to add a script that repairs the output afterward. First, find out which step made the output wrong. Often a project setting or a simpler build avoids the problem, and then you have no script to maintain.

**Go back when a workaround needs its own workaround.** Our shared [publishing workflow](https://github.com/Morrison-Lab/gha/issues/2255) is an example, as of December 2026:

1.  A large website ran out of memory while it rendered all its formats, so the workflow rendered one format at a time.
2.  The slides render, `quarto render --to revealjs --no-clean`, then deleted the files in `site_libs` that only the web pages use. The web pages lost their styles and menus.
3.  So the workflow gained another step, which saved every format’s `site_libs` and put them back at the end.

Step 3 repairs damage that step 1 caused. Only the web pages and the slides share `site_libs`, and a render that makes both together keeps all the files (tested with Quarto 1.11.10). A better fix would render those two together and split off only the formats that need the memory. A profile can hold that pair of formats, as in the next example.

**Choose what to build with settings, not by editing source files.** We wanted pull request previews to skip the slow formats. Each page listed every format in its own header, only to give each output file its own name, and a [profile](#sec-quarto-profiles) cannot remove a format that a page lists. So several of our sites run a script that [edits the source files before each preview](https://github.com/Morrison-Lab/gha/issues/2256).

Quarto can name the files from the project settings instead. With `output-ext`, no page has to list a format:

``` yaml
# _quarto.yml
profile:
  default: handouts
format:
  html: default
  revealjs:
    output-ext: slides.html
```

``` yaml
# _quarto-handouts.yml
format:
  docx: default
```

`quarto render` makes all three formats, with the slides in `index.slides.html`. `quarto render --profile preview` leaves out the Word files, and no source file changes. Naming any profile replaces the default one, so `handouts` is not used and `preview` needs no file of its own.

On an existing site, `output-ext` changes the addresses of the slides, for example from `index-slides.html` to `index.slides.html`. Redirect the old addresses, or links to them will break.

**Share one fix for a real gap in the tool.** Sometimes Quarto cannot do what you need. Then:

- Search the [Quarto issue tracker](https://github.com/quarto-dev/quarto-cli/issues), and report the gap if nobody has.
- Build the fix once, as a [Quarto extension](https://quarto.org/docs/extensions/) with version numbers, and install it in each project that needs it.
- Link the issue in the extension’s README, so that you know when you can remove the extension.

If each project writes its own fix, the fixes drift apart, and authors have to follow different rules on each site.

### 8.5 Advanced Troubleshooting

For more specialized issues, consult the [official Quarto Troubleshooting Guide](https://quarto.org/docs/troubleshooting/), which covers:

- Jupyter engine debugging and kernel issues
- Lua filter debugging and tracing
- Julia-specific troubleshooting
- Detailed environment and dependency diagnostics
- Installation problems (including macOS installer logs)

When seeking help on the [Quarto issue tracker](https://github.com/quarto-dev/quarto-cli/issues), include diagnostic information from `quarto check` and relevant log files.

## 9 Additional Resources

### 9.1 Official Documentation

- [Quarto Official Guide](https://quarto.org/docs/guide/) - comprehensive official documentation
- [Quarto Books Guide](https://quarto.org/docs/books/) - documentation specific to creating books
- [Quarto Publishing Guide](https://quarto.org/docs/publishing/) - how to publish your Quarto content online
- [Quarto Getting Started](https://quarto.org/docs/get-started/) - installation and basic usage

### 9.2 Learning Resources

- [Quarto for Scientists](https://github.com/njtierney/qmd4sci) - Nicholas Tierney’s course, for people who know some R or Python but have not used Quarto
- [R for Data Science - Quarto Chapter](https://r4ds.hadley.nz/quarto.html) ([Wickham et al. 2023](#ref-wickham2023r4ds)) - excellent introduction to using Quarto with R
- [Quarto: The Practical Guide](https://quarto-tpg.com/) - a book in progress by Mine Cetinkaya-Rundel and Charlotte Wickham, for both new and experienced users
- [A Quarto tip a day](https://mine-cetinkaya-rundel.github.io/quarto-tip-a-day/) - 31 short tips from 2022 on citations, slides, websites, and code chunks
- [Quarto for amsmath LaTeX users](https://nmfs-opensci.github.io/quarto-amsmath/) - how to write and number complex equations so that they work in both HTML and PDF
- [litedown: R Markdown Reimagined](https://pkg.yihui.org/litedown/book/) - a book by Yihui Xie on [`{litedown}`](https://pkg.yihui.org/litedown/), a lightweight R Markdown implementation aimed at simplicity and speed
- [Regression Models for Epidemiology](https://d-morrison.github.io/rme/) - example of a Quarto book with profiles for rendering chapters as slides
- [UCD-SERG Lab Manual Source](https://github.com/UCD-SERG/lab-manual) - a Quarto book whose source provides examples of:
  - Book structure and organization
  - Using includes for modular content
  - Configuring multiple output formats (HTML, PDF, ePub, Word)
  - Cross-references for figures, tables, and sections

### 9.3 Templates

- [Quarto Book Template (`qbt`)](https://github.com/Morrison-Lab/qbt) - our recommended book template
- [Quarto Website Template (`qwt`)](https://github.com/Morrison-Lab/qwt) - our recommended website template, with slide, PDF, and Word output for each page
- [Coatless Tutorials Quarto Book Template](https://github.com/coatless-tutorials/quarto-book-template) - another frequently-used template with helpful examples
- [DataLab Quarto Template](https://github.com/d-rug/datalab_template_quarto) - template from the UC Davis DataLab and Davis R Users Group

### 9.4 Extensions and Tools

- [`include-code-files`](https://github.com/quarto-ext/include-code-files) - Quarto filter extension to include external code files directly inside fenced code blocks with syntax highlighting and line slicing
- [`quarto-webr`](https://quarto-webr.thecoatlessprofessor.com/) - community extension that lets readers edit and run R code in their browser, with no R server. Its site points to `quarto-live` as the official alternative.

### 9.5 Development Roadmap and Known Issues

The Quarto development team uses GitHub “epics” to track collections of related bugs and planned improvements. These are useful for staying informed about known limitations and upcoming features:

- [All open Quarto epics](https://github.com/quarto-dev/quarto-cli/issues?q=is%3Aopen+is%3Aissue+label%3Aepic) - index of all open epic issues in the Quarto CLI repository
- [reveal.js bugs & improvements epic](https://github.com/quarto-dev/quarto-cli/issues/4894) - example epic tracking reveal.js-related issues

### 9.6 Related chapters

For additional context about using Quarto:

- [R Coding Practices](../chapters/coding-practices.llms.md#sec-r-coding-practices) - R coding practices that apply to code in Quarto documents
- [Quarto chunk decomposition](../chapters/software-design.llms.md#sec-decompose-qmd-chunks) - How to move long code chunks into functions
- [R Code Style](../chapters/coding-style.llms.md#sec-r-code-style) - Code style guidelines including formatting for Quarto documents
- [Git and GitHub](../chapters/github.llms.md#sec-github) - Version control for Quarto projects

Back to top

## References

Gewerd-Strauss. 2023. “Mermaid Rendering to Docx Halts Indefinitely When Run Through Command Line.” Quarto Development Team. <https://github.com/orgs/quarto-dev/discussions/6085>.

“Quarto Cannot Render Mermaid or Dot Images to Docx and Pdf Formats.” 2023. Quarto Development Team. <https://github.com/quarto-dev/quarto-cli/issues/3809>.

Wickham, Hadley, Mine Çetinkaya-Rundel, and Garrett Grolemund. 2023. *R for Data Science*. 2nd ed. O’Reilly Media. <https://r4ds.hadley.nz/>.
