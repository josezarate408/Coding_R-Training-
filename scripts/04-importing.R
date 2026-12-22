# Chapter 4: Importing and inspecting data
# Open R-Training.Rproj first, so the paths to the data folder work.
# Run one line at a time with Ctrl + Enter (Mac: Cmd + Return).

library(tidyverse)

# File paths and working directories ------------------------------------

# getwd()

list.files("data")

# This one stops with an error on purpose. Remove the # to try it.
# read_csv("data/messy_survy.csv")

# Installing and loading packages ---------------------------------------

# # once per computer
# install.packages(c("tidyverse", "readxl", "janitor", "skimr"))

library(tidyverse)
library(readxl)

# Reading a CSV file ----------------------------------------------------

raw <- read_csv("data/messy_survey.csv")

raw

# Reading an Excel file -------------------------------------------------

excel_sheets("data/messy_survey.xlsx")

read_excel("data/messy_survey.xlsx", sheet = "Survey") %>%
  head(5)

from_excel <- read_excel("data/messy_survey.xlsx",
                         sheet = "Survey", skip = 3)
dim(from_excel)

read_excel("data/messy_survey.xlsx", sheet = "Schools")

# Inspecting dataset dimensions -----------------------------------------

dim(raw)      # rows, then columns
nrow(raw)
ncol(raw)
names(raw)

head(raw, 3)
tail(raw, 3)

# Identifying variable types --------------------------------------------

glimpse(raw)

raw %>%
  count(`Sleep (hrs)`) %>%
  filter(str_detect(`Sleep (hrs)`, "[A-Za-z]"))

# Understanding dataset structure ---------------------------------------

raw %>%
  summarise(
    lowest  = min(`Stress Fall`, na.rm = TRUE),
    average = mean(`Stress Fall`, na.rm = TRUE),
    highest = max(`Stress Fall`, na.rm = TRUE)
  )

raw %>% count(School)

raw %>%
  summarise(across(everything(), \(x) sum(is.na(x)))) %>%
  glimpse()

# Everything at once with skimr -----------------------------------------

# library(skimr)
# skim(raw)

# What is one row? ------------------------------------------------------

raw %>%
  summarise(rows     = n(),
            students = n_distinct(`Student ID`))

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
