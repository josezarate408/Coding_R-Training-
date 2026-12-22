# Chapter 2: Understanding R syntax
# Open R-Training.Rproj first, so the paths to the data folder work.
# Run one line at a time with Ctrl + Enter (Mac: Cmd + Return).

library(tidyverse)

# Parentheses, brackets, and braces -------------------------------------

# Parentheses: do this --------------------------------------------------

hours <- c(7, 6, 8, 5)
mean(hours)
(2 + 3) * 4

# Brackets: pick these --------------------------------------------------

hours[2]
hours[c(1, 3)]

# Braces: keep these together -------------------------------------------

sleep <- 5

if (sleep < 7) {
  gap <- 7 - sleep
  print(gap)
}

to_minutes <- function(h) {
  h * 60
}

to_minutes(7.5)

# Quotation marks and commas --------------------------------------------

# Quotation marks: text or a name? --------------------------------------

city <- "Salinas"
city
"city"

# This one stops with an error on purpose. Remove the # to try it.
# school <- Lincoln

# Commas: between things ------------------------------------------------

grades <- c(6, 7, 8)
round(3.14159, digits = 3)

# This one stops with an error on purpose. Remove the # to try it.
# c(6, 7 8)

# This one stops with an error on purpose. Remove the # to try it.
# c(6, 7, )

student <- c(
  name  = "Ana",
  grade = "7",
  city  = "Salinas"
)
student

# Arithmetic operators --------------------------------------------------

200 %/% 60
200 %% 60

6 + 8 / 2
(6 + 8) / 2

hours * 60

# Comparison operators --------------------------------------------------

hours
hours >= 7
sum(hours >= 7)

langs <- c("Spanish", "Arabic", "English", "Tagalog")
langs %in% c("Spanish", "Tagalog")

# Logical operators -----------------------------------------------------

sleep  <- c(5, 8, 6, 9)
stress <- c(9, 3, 4, 8)

sleep < 7 & stress > 7     # tired AND stressed
sleep < 7 | stress > 7     # tired OR stressed (or both)
!(sleep < 7)               # NOT tired

grade <- c(6, 7, 8, 6)
grade == 7 | 8

grade == 7 | grade == 8
grade %in% c(7, 8)

# Function nesting ------------------------------------------------------

round(mean(c(7, 6.5, 8.2)), 1)

x <- c(4, 9, 16, 25)
round(sqrt(sum(sort(x))), 2)

# The pipe operator -----------------------------------------------------

library(tidyverse)

x %>% sum()

# One piece of code, several lines --------------------------------------

round(sqrt(sum(sort(x))), 2)

step1 <- sort(x)
step2 <- sum(step1)
step3 <- sqrt(step2)
round(step3, 2)

x %>%
  sort() %>%
  sum() %>%
  sqrt() %>%
  round(2)

# How to lay it out -----------------------------------------------------

# Running and fixing it -------------------------------------------------

x %>%
  sort() %>%
  sum() %>%
  # sqrt() %>%
  round(2)

# Saving the result -----------------------------------------------------

answer <- x %>%
  sum() %>%
  sqrt()

answer

# The other pipe you'll see: |> -----------------------------------------

c(7, 6, 8) %>% mean()
c(7, 6, 8) |> mean()

# Reading code out loud -------------------------------------------------

# tired <- survey %>%
#   filter(sleep_hours < 7 & grade %in% c(7, 8)) %>%
#   arrange(desc(stress_fall))

# Your turn -------------------------------------------------------------

# Remove the # signs, fill in each ___, and run it. Solutions are on the website.

# 1. Fix the punctuation: Three syntax mistakes are hiding here. Fix them so the code runs and second holds the second language.
# langs <- c("Spanish" "Tagalog", "Arabic)
# second <- langs(2)
# second

# 2. Ask two questions at once: Make flag TRUE for students who sleep under 7 hours and have stress of 8 or more. Then count them.
# sleep  <- c(6, 8, 5, 6.5, 9)
# stress <- c(9, 8, 8, 4, 2)
#
# flag <- sleep ___ 7 ___ stress ___ 8
# how_many <- sum(flag)
# how_many

# 3. Unnest it with a pipe: Rewrite round(sqrt(sum(x)), 1) as a pipe, and store it in piped.
# library(tidyverse)
# x <- c(12, 30, 9)
#
# piped <- x %>%
#   ___ %>%
#   ___ %>%
#   ___
# piped

# 4. Fix the broken pipe: This should store the average of hours, rounded to 1 digit, in avg. The pipes are in the wrong places. Fix the layout.
# library(tidyverse)
# hours <- c(7, 6.5, 8.2)
#
# avg <- hours
#   %>% mean()
#   %>% round(1)
# avg
