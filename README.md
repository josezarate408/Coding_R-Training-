# R Training for Beginners

A hands-on introduction to R, from the first line of code to a finished graph, built around one very messy practice dataset.

**Read it online:** https://josezarate408.github.io/Coding_R-Training-/ (needs GitHub Pages: Settings → Pages → Deploy from a branch → `main`, `/ (root)`)

| Chapter | Topics |
|---|---|
| 1. Getting started | RStudio, objects, functions, packages, reading errors |
| 2. Understanding R syntax | Brackets, quotes and commas, operators, nesting, the pipe `%>%` and multi-line code |
| 3. Data types and structures | Vectors, factors, lists, matrices, data frames, tibbles, subsetting |
| 4. Importing and inspecting data | CSV and Excel, paths, packages, dimensions, types, structure |
| 5. Data cleaning | Renaming, missing values, text, recoding, types, duplicates, outliers |
| 6. Data manipulation with dplyr | `select()` `filter()` `arrange()` `mutate()` `group_by()` `summarise()` `across()` |
| 7. Advanced data wrangling | Joins, pivots, conditional changes, dates, strings |
| 8. Data visualization with ggplot2 | Mappings, histograms, boxplots, scatterplots, bar charts, facets, exporting |
| 9. Making APA tables | Descriptives, participants and group comparisons, styled in APA 7 and saved to Word |
| 10. Playground | Codebook, missions and an open sandbox |

## Use it in RStudio

1. Download the repo (**Code → Download ZIP**) and unzip it.
2. Open `R-Training.Rproj`.
3. Run `install.packages(c("tidyverse", "readxl", "janitor", "skimr", "flextable"))` once.
4. Open a file in `scripts/` and run it line by line. `scripts/apa_table.R` is a reusable APA table function.

## The data

All of it is invented. No real students or schools.

- `data/messy_survey.csv` and `.xlsx`: 252 messy rows
- `data/schools.csv`, `data/counselor_visits.csv`: tables to join
- `data/clean_survey.csv`: the answer key, 240 rows

## Changing the book

Chapters are in `book/src/` (`.Rmd` for the text, `.extra.yml` for quizzes and challenges). The piece-by-piece code explanations come from `book/pieces.py`; the build stops if any piece of code has no explanation. To rebuild, you need R, pandoc, the packages above, and Python with PyYAML and openpyxl:

```
Rscript book/make_data.R && python3 book/make_xlsx.py   # only to regenerate the data
python3 book/build.py                                   # all chapters, or add numbers: 5 8
Rscript book/make_graphs.R                               # images for the Graph builder
python3 book/make_scripts.py
```
