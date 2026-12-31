# Reading and Saving Data

Code

Published

Last modified: 2026-12-31 15:48:36 (PST)

# 1 RDS Files (Preferred)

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

# 2 Data Files Inside a Package

An R package keeps the datasets that it offers to users in its `data/` folder. Those files are `.rda` files, which is another name for `.RData`. `usethis::use_data()` creates them, one dataset in each file. Packages are the one place where the `.rda` format is the normal choice. Data that only the package’s own functions use goes in `R/sysdata.rda`, which `usethis::use_data(internal = TRUE)` creates.

The `data/` folder has one advantage and two drawbacks:

- `devtools::load_all()` makes the datasets available without any further code.
- For the same reason, a script never shows where the data came from, which can confuse someone who reads it.
- Each dataset needs a documentation page. Without one, `R CMD check` gives a warning.

Never put private data in a package, because everyone who installs the package gets a copy. Keep it outside the repository, and read it with `readr::read_rds()`, so that the script shows the step.

# 3 CSV Files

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

# 4 The here package

The `here` package is one great R package that helps multiple collaborators deal with the mess that is working directories within an R project structure. Let’s say we have an R project at the path `/home/oski/Some-R-Project`. My collaborator might clone the repository and work with it at some other path, such as `/home/bear/R-Code/Some-R-Project`. Dealing with working directories and paths explicitly can be a very large pain, and as you might imagine, setting up a Config with paths requires those paths to flexibly work for all contributors to a project. This is where the `here` package comes in, and [here is a great vignette describing it](https://here.r-lib.org/articles/here.html).

*See also [The here Package](../chapters/coding-style.llms.md#sec-here-package-style) for code style guidelines on using the here package.*

# 5 Integrating Box and Dropbox

Box and Dropbox are cloud-based file sharing systems that are useful when dealing with large files. When scripts generate large output files, the files can slow down the workflow if they are pushed to GitHub. If nobody pushes them, collaboration is difficult, since not everyone has a copy of each file, unless we duplicate files and share them manually. The files might also take up a lot of local storage. Box and Dropbox help us avoid these issues by automatically storing the files, reading data, and writing data back to the cloud.

Box and Dropbox are separate platforms, but we can use either one to store and share files. To use them, we can install the packages that have been created to integrate Box and Dropbox into R. The set-up instructions are detailed below.

Make sure to authenticate before reading and writing from either Box or Dropbox. The authentication commands should go in the configuration file; it only needs to be done once. This will prompt you to give your login credentials for Box and Dropbox and will allow your application to access your shared folders.

## 5.1 Box

Follow the instructions in this section to use the `boxr` package. Note that there are a few setup steps that need to be done on the box website before you can use the `boxr` package, [explained here](https://r-box.github.io/boxr/articles/boxr-app-interactive.html#create) in the section “Creating an Interactive App.” This gets the authentication keys that must be put in box. Once that is done, add the authentication keys to your code in the configuration file, with `box_auth(client_id = "<your_client_id>", client_secret = "<your_client_secret_id>")`. It is also important to set the default working directory so that the code can reference the correct folder in box: `box_setwd(<folder_id>)`. The folder ID is the sequence of digits at the end of the URL.

Further details can be found [here](https://github.com/r-box/boxr).

## 5.2 Dropbox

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

# 6 Coding with R and Python

If you’re using both R and Python, you may wish to check out the [Feather package](https://cran.r-project.org/package=feather) for exchanging data between the two languages [extremely quickly](https://blog.rstudio.com/2016/03/29/feather/).

Back to top
