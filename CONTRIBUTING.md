# Contributing to Principles of Scientific Computing

Thank you for your interest in contributing to this site!

## How to contribute

### For authors

If you're working on content for this site:

1. **Create a new branch** for your work:
   ```bash
   git checkout -b your-topic
   ```

2. **Edit or create `.qmd` files** for your chapter,
   under `chapters/`.
   Each chapter is one page, such as `chapters/github.qmd`.
   A long chapter can keep its sections in a folder of the same name, such as `chapters/github/`,
   and pull them in with `{{< include >}}`.
   Start each section file's name with an underscore, such as `chapters/github/_sec-cli-tools.qmd`.
   Quarto never renders such a file as a page of its own.
   Add a new chapter to both the navbar and the sidebar in `_quarto-website.yml`,
   in the same order.

3. **Preview your changes** locally:
   ```bash
   git submodule update --init --recursive   # once, after cloning
   quarto preview
   ```

4. **Commit your changes**:
   ```bash
   git add .
   git commit -m "Add chapter on your topic"
   ```

5. **Push and create a pull request**:
   ```bash
   git push origin your-topic
   ```

### Content guidelines

- Use clear, concise language
- Include code examples where appropriate
- Add references to `references.bib` for any citations
- Use appropriate headings (h2 `##` for main sections, h3 `###` for subsections)
- Store images locally under `assets/images/`, not as external URLs
- Test code examples to ensure they work

### Markdown formatting

- Use **bold** for emphasis on terms
- Use `code` formatting for inline code, file names, and commands
- Use code blocks with language specification for longer code examples
- Use callout boxes for important information:
  ```markdown
  ::: {.callout-note}
  Important information here
  :::
  ```

### Adding images

1. Place images in the `assets/images/` directory
2. Reference them with a path relative to the page;
   from a page in `chapters/`, that is:
   ```markdown
   ![Caption text](../assets/images/your-image.png){#fig-label}
   ```

### Adding a learning resource

Add a record to the list it belongs to in `chapters/data/resources.yml`.
The comment at the top of that file says what each field holds.
A page prints a list with `{{< resources KEY >}}`.

### Adding an R style rule

Add a row for the rule to `chapters/data/style-rules.csv`,
which the "Rules that a linter checks" section of the R Code Style page prints.
The comment at the top of `chapters/data/style-rules.lua` says what each column holds.
Update the row when a linter in `lms/` starts to check the rule.
The `lms` tests fail
when the file and the linters disagree about what is on by default.

### Adding examples in another language

Update the coverage table when a page gets its first example in a language.
Add or change the page's row in `chapters/data/coverage.csv`,
which the Languages section of the home page prints.
The comment at the top of `chapters/data/coverage.lua` says what each status means.
The home page fails to render when a status and the page's code blocks disagree,
and when a listed page has code in a language that its topic has no row for.

### Adding URLs

When adding external links to your content, please ensure:

1. **URLs are valid and reachable** - The repository has an automated link checker that runs weekly and on every push/pull request
2. **Use HTTPS when possible** - Prefer secure URLs over HTTP
3. **Check link stability** - Use permanent links (permalinks) when available rather than URLs that might change

The link checker workflow will automatically:

- Check all URLs in `.qmd`, `.md`, and `.html` files
- Report broken or unreachable links
- Create issues for broken links that need attention

If you need to exclude certain URLs from checking (e.g., example URLs), add them to the `lychee.toml` configuration file.

#### Manual override for link checking

If you have manually verified all links in your pull request and want to skip the automated link checker, you can add the **`links checked by hand`** label to your PR. This will cause the link checker workflow to skip the check for that specific pull request, while still running on the main branch and scheduled checks.

### Citations

Add BibTeX entries to `references.bib`:

```bibtex
@article{authorYEAR,
  title={Article Title},
  author={Author, First and Author, Second},
  journal={Journal Name},
  year={2024}
}
```

Then cite in text: `@authorYEAR`

## Questions?

If you have questions about contributing, please open an issue in the repository.
