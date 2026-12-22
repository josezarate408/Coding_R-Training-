# Chapter 4: Importing and inspecting data
# Open R-Training.Rproj first, so the paths to the data folder work.
# Run one line at a time with Ctrl + Enter (Mac: Cmd + Return).

library(tidyverse)

# File paths and working directories ------------------------------------

# getwd()

# What it does:
#   "Get working directory." The parentheses are empty because it needs
#   nothing from you.

list.files("data")

# What it does:
#   Lists every file in the folder called data. Copy names from here to avoid
#   typos.

# This one stops with an error on purpose. Remove the # to try it.
# read_csv("data/messy_survy.csv")

# Installing and loading packages ---------------------------------------

# # once per computer
# install.packages(c("tidyverse", "readxl", "janitor", "skimr"))

# What it does:
#   c() holds the four package names, so one command installs them all.

library(tidyverse)
library(readxl)

# What it does:
#   Loads both packages for this session. readxl is installed with the
#   tidyverse, but you have to load it yourself.

# Reading a CSV file ----------------------------------------------------

raw <- read_csv("data/messy_survey.csv")

raw

# What it does:
#   What happened:
#   - read_csv() opened the file, used the first row as column names, and
#     guessed each column's type.
#   - We stored the table as raw. Keep that name for the untouched original
#     and never overwrite it.
#   - Names with spaces, like Student ID, are shown with backticks. You'll
#     rename them in Chapter 5.

# Reading an Excel file -------------------------------------------------

excel_sheets("data/messy_survey.xlsx")

# What it does:
#   Lists the names of the sheets (the tabs at the bottom in Excel).

read_excel("data/messy_survey.xlsx", sheet = "Survey") %>%
  head(5)

# What it does:
#   - sheet = "Survey" picks the tab to read.
#   - %>% head(5) shows only the first five rows.

from_excel <- read_excel("data/messy_survey.xlsx",
                         sheet = "Survey", skip = 3)
dim(from_excel)

# What it does:
#   - skip = 3 ignores the first three rows, so the fourth becomes the column
#     names.
#   - dim() confirms the size: 252 rows and 14 columns.

read_excel("data/messy_survey.xlsx", sheet = "Schools")

# Inspecting dataset dimensions -----------------------------------------

dim(raw)      # rows, then columns
nrow(raw)
ncol(raw)
names(raw)

# What it does:
#   dim() gives both numbers. nrow() and ncol() give one each, and names()
#   lists the columns.

head(raw, 3)
tail(raw, 3)

# What it does:
#   head(raw, 3) shows the first 3 rows and tail(raw, 3) the last 3. Without a
#   number, you get 6.

# Identifying variable types --------------------------------------------

glimpse(raw)

raw %>%
  count(`Sleep (hrs)`) %>%
  filter(str_detect(`Sleep (hrs)`, "[A-Za-z]"))

# What it does:
#   What each part does:
#   - count() lists each different value with how often it appears.
#   - str_detect(..., "[A-Za-z]") asks "is there a letter in it?" and filter()
#     keeps the ones that say yes.
#   - The backticks    are needed because the name has a space and
#     parentheses.

# Understanding dataset structure ---------------------------------------

raw %>%
  summarise(
    lowest  = min(`Stress Fall`, na.rm = TRUE),
    average = mean(`Stress Fall`, na.rm = TRUE),
    highest = max(`Stress Fall`, na.rm = TRUE)
  )

# What it does:
#   - summarise() makes a new, one-row table. Each line inside is one column:
#     a name you choose, =, and what to calculate.
#   - min(), mean() and max() find the smallest, average and largest value.
#   - The backticks are there because Stress Fall has a space in it.

raw %>% count(School)

# What it does:
#   One row for each different spelling. n is how many times it appears.

raw %>%
  summarise(across(everything(), \(x) sum(is.na(x)))) %>%
  glimpse()

# What it does:
#   - everything() means every column.
#   - is.na(x) marks the missing values as TRUE, and sum() counts them.
#   - glimpse() turns the wide result on its side so it's easy to read.

# Everything at once with skimr -----------------------------------------

# library(skimr)
# skim(raw)

# What it does:
#   skim() takes the whole table and reports on every column, with text and
#   numbers in separate sections.

# What is one row? ------------------------------------------------------

raw %>%
  summarise(rows     = n(),
            students = n_distinct(`Student ID`))

# What it does:
#   - n() counts the rows.
#   - n_distinct() counts how many different IDs there are.

# Your turn -------------------------------------------------------------

# Remove the # signs, fill in each ___, and run it. Solutions are on the website.

# 1. Import and measure: Read data/counselor_visits.csv into visits. Store its number of rows in n_visits.
# library(tidyverse)
# visits <- ___("data/counselor_visits.csv")
# n_visits <- ___(visits)
# n_visits

# 2. Hunt for spellings: How many different ways was gender written in the messy survey? Count each one and store the table in g.
# library(tidyverse)
# raw <- read_csv("data/messy_survey.csv")
#
# g <- raw %>% ___(gender)
# g
