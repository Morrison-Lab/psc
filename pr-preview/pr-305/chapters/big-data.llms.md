# Big data

Code

Published

Last modified: 2026-12-31 14:03:05 (PST)

## 1 The data.table package

It may also be the case that you’re working with very large datasets. Generally I would define this as 10+ million rows. As is outlined in this document, the 3 main players in the data analysis space are Base R, `tidyverse` (more specifically, `dplyr`), and `data.table`. For a majority of things, Base R is inferior to both `dplyr` and `data.table`, with concise but less clear syntax and less speed. `dplyr` is architected for medium and smaller data, and while it’s very fast for everyday usage, it trades off maximum performance for ease of use and syntax compared to `data.table`. An overview of the `dplyr` vs `data.table` debate can be found in [this Stack Overflow post](https://stackoverflow.com/questions/21435339/data-table-vs-dplyr-can-one-do-something-well-the-other-cant-or-does-poorly/27840349#27840349) and all 3 answers are worth a read.

You can also get much of `data.table`’s speed while keeping `dplyr` syntax, which I find to be the best of both worlds. [`{dtplyr}`](https://dtplyr.tidyverse.org/) provides a `data.table` backend for `dplyr`: wrap any data frame with `dtplyr::lazy_dt()`, and `dplyr` verbs are translated into `data.table` code. Running `dplyr` verbs on a plain `data.table` (for example, one made with `as.data.table()`) does not do this translation. A `lazy_dt()` pipeline is lazy: nothing runs until you collect the result with `as_tibble()`, `as.data.table()`, or `collect()`.

If you want to test whether using a certain coding approach increases speed, consider the `tictoc` package. Run `tic()` before a code chunk and `toc()` after to measure the amount of system time it takes to run the chunk. For example, you might use this to decide if you *really* need to switch a code chunk from `dplyr` to `data.table`.

## 2 Large files in Python and Julia

Reading a whole file into a pandas or DataFrames.jl table needs memory for every row and column. A query engine reads only the columns that a query uses, and it can work through a file that is larger than memory:

- [Polars](https://docs.pola.rs/) is a data frame package for Python. `scan_csv()` and `scan_parquet()` describe a query without running it, and `collect()` runs it.
- [DuckDB](https://duckdb.org/docs/stable/) runs SQL on CSV and Parquet files, with no database to set up. It has packages for Julia, Python, and R.

Both examples read `visits.csv`, which has one row per visit. They count the infected visits at each age and site. In Python, first run `python -m pip install polars`. In Julia, first run `using Pkg`, then `Pkg.add(["DataFrames", "DuckDB"])`.

> **NOTE:**
>
> A short Python script writes `visits.csv`, with 2 million made-up visits. Before you run it, install its packages with `python -m pip install numpy polars`:
>
> ``` python
> import numpy as np
> import polars as pl
>
> n_visits = 2_000_000
> rng = np.random.default_rng(seed=1)
> age = rng.integers(20, 80, n_visits)
> site = rng.choice(["A", "B", "C"], n_visits)
> log_odds = -3 + 0.03 * age + 0.4 * (site == "B") - 0.2 * (site == "C")
> risk = 1 / (1 + np.exp(-log_odds))
> infected = (rng.random(n_visits) < risk).astype(int)
>
> visits = pl.DataFrame({"age": age, "site": site, "infected": infected})
> visits.write_csv("visits.csv")
> ```

## Python

``` python
import polars as pl

counts = (
    pl.scan_csv("visits.csv")
    .group_by("age", "site")
    .agg(
        pl.col("infected").sum().alias("infected"),
        (1 - pl.col("infected")).sum().alias("not_infected"),
    )
    .collect(engine="streaming")
)
```

`engine="streaming"` makes Polars work through the file in batches.

## Julia

``` julia
using DataFrames, DuckDB

connection = DBInterface.connect(DuckDB.DB, ":memory:")
query = """
    SELECT age, site, avg(infected) AS share_infected, count(*) AS n
    FROM 'visits.csv'
    GROUP BY age, site
"""
counts = DataFrame(DBInterface.execute(connection, query))
DBInterface.close!(connection)
```

`":memory:"` means that DuckDB creates no database file.

If you will read a large CSV file more than once, save it as a [Parquet](https://parquet.apache.org/) file. Parquet stores each column separately, so a query can skip the columns that it does not need.

To time a step in Python, call `time.perf_counter()` before and after it. In Julia, put `@time` in front of the call. Run the call twice and use the second time, because the first one includes compiling the code.

## 3 Using downsampled data

When a dataset is very large, save a “downsampled” copy of it to develop your code with. For example, draw 1% of its rows at random, stratified by any important variables, such as year or household id. You can then write and test your code efficiently, without loading a dataset so large that RStudio freezes. Check which dataset you are working with, and label output accordingly.

## 4 Regression on data that does not fit in memory

`lm()` and `glm()` need the whole dataset in memory, and the model they return keeps a copy of much of it. In our test with 100,000 simulated rows and two predictors, the `glm()` result took about 54 MB.

[`{biglm}`](https://cran.r-project.org/package=biglm) fits the same models one chunk of rows at a time. The memory it needs depends on the chunk size and the number of coefficients, not on the number of rows. In the same test, the result from `{biglm}` 0.9-3 took about 0.2 MB, and the coefficients agreed with those from `glm()` to 10 decimal places.

Before you switch, check whether you need every row or every column at once. Dropping the columns that the model does not use, or developing on [downsampled data](#sec-using-downsampled-data), is often enough.

### 4.1 Fit a model from a database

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

### 4.2 Checks before you trust the result

- **Give every factor its full set of levels.** The levels must be the same in every chunk, and `{biglm}` checks only that each chunk gives the same number of coefficients. In our test, a text column held sites A and B in the first chunk and sites B and C in the second. The model came back with no error or warning, but it had only one site coefficient instead of two, and its value was wrong. To get the right model, list the levels in the formula, as in the [database example](#sec-biglm-database).
- **Leave out terms that depend on the data.** A term such as `scale(age)` is computed separately in each chunk, so it means something different each time. Compute the mean and standard deviation first, and write them into the formula as constants.
- **Look for the convergence warning.** `bigglm()` stops after 8 iterations by default and warns if it has not converged. Raise `maxit`, or supply `start` values, and fit it again.
- **Plan for fewer tools afterward.** The result holds no residuals or fitted values, because the rows are gone. `anova()` does not work on it either.

To check your setup, fit the model to a sample that does fit in memory with both `glm()` and `bigglm()`, and compare the coefficients.

### 4.3 Fit a logistic regression to counts

When the predictors take few distinct values, you do not need every row to fit a logistic regression. The counts for each combination of values give the same coefficients and standard errors. This method works in any language, and the query in [Section 2](#sec-large-files) already made the counts.

In Python, first run `python -m pip install pandas pyarrow statsmodels`. In Julia, first run `using Pkg`, then `Pkg.add("GLM")`.

## Python

``` python
import statsmodels.api as sm
import statsmodels.formula.api as smf

model = smf.glm(
    formula="infected + not_infected ~ age + site",
    data=counts.to_pandas(),
    family=sm.families.Binomial(),
).fit()
print(model.summary())
```

## Julia

``` julia
using GLM

model = glm(
    @formula(share_infected ~ age + site),
    counts,
    Binomial(),
    LogitLink();
    wts = float.(counts.n),
)
coeftable(model)
```

statsmodels takes the two counts, but GLM.jl takes the share of visits that were infected, with the number of visits as the weight. The two queries make different columns for that reason.

For the made-up file in [Section 2](#sec-large-files), the query turns 2 million rows into 180 rows of counts. Python and Julia give the same coefficients and standard errors. To compare them with a fit to every row, read the whole file and use the formula `infected ~ age + site`. The two fits agree to 9 decimal places.

A predictor with many distinct values leaves almost as many counts as rows. An exact weight is one example. Then use a [downsampled copy](#sec-using-downsampled-data), or fit the model in chunks with `{biglm}`.

## 5 Optimal RStudio set up

Using the following settings will help ensure a smooth experience when working with big data. In RStudio, go to the “Tools” menu, then select “Global Options”. Under “General”:

**Workspace**

- **Uncheck** Restore RData into workspace at startup
- Save workspace to RData on exit – choose **never**

**History**

- **Uncheck** Always save history

Unfortunately RStudio often gets slow and/or freezes after hours working with big datasets. Sometimes it is much more efficient to just use Terminal / gitbash to run code and make updates in git.

Back to top
