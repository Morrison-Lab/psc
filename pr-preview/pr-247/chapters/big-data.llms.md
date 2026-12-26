# Big data

Code

Published

Last modified: 2026-12-25 16:09:28 (PST)

## 1 The data.table package

It may also be the case that you’re working with very large datasets. Generally I would define this as 10+ million rows. As is outlined in this document, the 3 main players in the data analysis space are Base R, `tidyverse` (more specifically, `dplyr`), and `data.table`. For a majority of things, Base R is inferior to both `dplyr` and `data.table`, with concise but less clear syntax and less speed. `dplyr` is architected for medium and smaller data, and while it’s very fast for everyday usage, it trades off maximum performance for ease of use and syntax compared to `data.table`. An overview of the `dplyr` vs `data.table` debate can be found in [this Stack Overflow post](https://stackoverflow.com/questions/21435339/data-table-vs-dplyr-can-one-do-something-well-the-other-cant-or-does-poorly/27840349#27840349) and all 3 answers are worth a read.

You can also get much of `data.table`’s speed while keeping `dplyr` syntax, which I find to be the best of both worlds. [`{dtplyr}`](https://dtplyr.tidyverse.org/) provides a `data.table` backend for `dplyr`: wrap any data frame with `dtplyr::lazy_dt()`, and `dplyr` verbs are translated into `data.table` code. Running `dplyr` verbs on a plain `data.table` (for example, one made with `as.data.table()`) does not do this translation. A `lazy_dt()` pipeline is lazy: nothing runs until you collect the result with `as_tibble()`, `as.data.table()`, or `collect()`.

If you want to test whether using a certain coding approach increases speed, consider the `tictoc` package. Run `tic()` before a code chunk and `toc()` after to measure the amount of system time it takes to run the chunk. For example, you might use this to decide if you *really* need to switch a code chunk from `dplyr` to `data.table`.

## 2 Using downsampled data

In our studies with very large datasets, we save “downsampled” data that usually includes a 1% random sample stratified by any important variables, such as year or household id. This allows us to efficiently write and test our code without having to load in large, slow datasets that can cause RStudio to freeze. Be very careful to be sure which dataset you are working with and to label results output accordingly.

## 3 Regression on data that does not fit in memory

`lm()` and `glm()` need the whole dataset in memory, and the model they return keeps a copy of much of it. In our test with 100,000 simulated rows and two predictors, the `glm()` result took about 54 MB.

[`{biglm}`](https://cran.r-project.org/package=biglm) fits the same models one chunk of rows at a time. The memory it needs depends on the chunk size and the number of coefficients, not on the number of rows. In the same test, the result from `{biglm}` 0.9-3 took about 0.2 MB, and the coefficients agreed with those from `glm()` to 10 decimal places.

Before you switch, check whether you need every row or every column at once. Dropping the columns that the model does not use, or developing on [downsampled data](#sec-using-downsampled-data), is often enough.

### 3.1 Fit a model from a database

`bigglm()` can read its chunks from a database table, so the data never has to fit in memory. It asks the database only for the columns in the formula. This example needs the `{biglm}`, `{DBI}`, and `{RSQLite}` packages, and a database file `visits.sqlite` that has a table named `visits`:

``` r
library(biglm)

connection <- DBI::dbConnect(
  drv = RSQLite::SQLite(),
  dbname = "visits.sqlite"
)

model <- bigglm(
  formula = infected ~ age + factor(site, levels = c("A", "B", "C")),
  data = connection,
  family = binomial(),
  tablename = "visits",
  chunksize = 50000
)

summary(model)

DBI::dbDisconnect(connection)
```

List the levels of `site` inside the formula, as here. `bigglm()` treats every name in the formula as a column to read, so a variable such as `site_levels` stops it with a “no such column” error.

`bigglm()` also accepts a data frame, or a function that returns the next chunk each time it is called. Its [reference manual](https://cran.r-project.org/web/packages/biglm/biglm.pdf) has an example of such a function, which reads a text file in pieces.

For a linear model, you can add the chunks yourself with `biglm()` and `update()`. Here `first_chunk` and `second_chunk` are data frames with the same columns:

``` r
model <- biglm(formula = weight ~ age, data = first_chunk)
model <- update(model, moredata = second_chunk)
```

### 3.2 Checks before you trust the result

- **Give every factor its full set of levels.** The levels must be the same in every chunk, and `{biglm}` checks only that each chunk gives the same number of coefficients. In our test, a text column held sites A and B in the first chunk and sites B and C in the second. The model came back with no error or warning, but it had only one site coefficient instead of two, and its value was wrong. To get the right model, list the levels in the formula, as in the [database example](#sec-biglm-database).
- **Leave out terms that depend on the data.** A term such as `scale(age)` is computed separately in each chunk, so it means something different each time. Compute the mean and standard deviation first, and write them into the formula as constants.
- **Look for the convergence warning.** `bigglm()` stops after 8 iterations by default and warns if it has not converged. Raise `maxit`, or supply `start` values, and fit it again.
- **Plan for fewer tools afterward.** The result holds no residuals or fitted values, because the rows are gone. `anova()` does not work on it either.

To check your setup, fit the model to a sample that does fit in memory with both `glm()` and `bigglm()`, and compare the coefficients.

## 4 Optimal RStudio set up

Using the following settings will help ensure a smooth experience when working with big data. In RStudio, go to the “Tools” menu, then select “Global Options”. Under “General”:

**Workspace**

- **Uncheck** Restore RData into workspace at startup
- Save workspace to RData on exit – choose **never**

**History**

- **Uncheck** Always save history

Unfortunately RStudio often gets slow and/or freezes after hours working with big datasets. Sometimes it is much more efficient to just use Terminal / gitbash to run code and make updates in git.

Back to top
