# Chapter 2: Understanding R syntax
# Open R-Training.Rproj first, so the paths to the data folder work.
# Run one line at a time with Ctrl + Enter (Mac: Cmd + Return).

library(tidyverse)

# Parentheses, brackets, and braces -------------------------------------

# Parentheses: do this --------------------------------------------------

hours <- c(7, 6, 8, 5)
mean(hours)
(2 + 3) * 4

# What it does:
#   - c(7, 6, 8, 5) combines four numbers, and <- stores them as hours.
#   - mean(hours) runs the function mean on them.
#   - In the last line there's no function name before the (, so the
#     parentheses only say "add first."

# Brackets: pick these --------------------------------------------------

hours[2]
hours[c(1, 3)]

# What it does:
#   - hours[2]: the 2nd value.
#   - hours[c(1, 3)]: the 1st and 3rd. To ask for more than one, put the
#     positions in c().

# Braces: keep these together -------------------------------------------

sleep <- 5

if (sleep < 7) {
  gap <- 7 - sleep
  print(gap)
}

# What it does:
#   What each part does:
#   - ( ) after if holds the question: is sleep less than 7?
#   - { opens the block. Everything up to } runs only when the answer is TRUE.
#   - gap is the number of hours short of 7, and print() shows it.

to_minutes <- function(h) {
  h * 60
}

to_minutes(7.5)

# What it does:
#   - function(h) says "make a function that takes one thing, and call it h
#     inside."
#   - h * 60 is what it does. A function gives back its last line.
#   - to_minutes(7.5) runs it with 7.5 in place of h.

# Quotation marks and commas --------------------------------------------

# Quotation marks: text or a name? --------------------------------------

city <- "Salinas"
city
"city"

# What it does:
#   - Line 1 stores the text "Salinas" under the name city.
#   - city prints what's stored.
#   - "city" prints the word itself, because quotes mean plain text.

# This one stops with an error on purpose. Remove the # to try it.
# school <- Lincoln

# Commas: between things ------------------------------------------------

grades <- c(6, 7, 8)
round(3.14159, digits = 3)

# What it does:
#   - In c(6, 7, 8), commas separate the values.
#   - In round(3.14159, digits = 3), a comma separates two arguments: the
#     number, and how many digits to keep.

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

# What it does:
#   Each line inside c() gives one value a name: name = "Ana" means "the piece
#   called name is Ana." There's a comma after every line except the last.

# Arithmetic operators --------------------------------------------------

200 %/% 60
200 %% 60

# What it does:
#   - 200 %/% 60: how many whole 60s fit in 200? 3.
#   - 200 %% 60: what's left over? 20.

6 + 8 / 2
(6 + 8) / 2

# What it does:
#   - Line 1: division goes first (8 / 2 = 4), then 6 + 4 = 10.
#   - Line 2: the parentheses go first (6 + 8 = 14), then 14 / 2 = 7.

hours * 60

# What it does:
#   R multiplies each of the four values in hours by 60 and gives back four
#   answers.

# Comparison operators --------------------------------------------------

hours
hours >= 7
sum(hours >= 7)

# What it does:
#   What each line does:
#   - hours >= 7 asks the question of every value and gives one answer each.
#   - sum() counts the TRUEs, because R treats TRUE as 1 and FALSE as 0. This
#     trick comes up all the time.

langs <- c("Spanish", "Arabic", "English", "Tagalog")
langs %in% c("Spanish", "Tagalog")

# What it does:
#   R takes each language in langs and asks "is it one of these two?" You get
#   one TRUE or FALSE for each.

# Logical operators -----------------------------------------------------

sleep  <- c(5, 8, 6, 9)
stress <- c(9, 3, 4, 8)

sleep < 7 & stress > 7     # tired AND stressed
sleep < 7 | stress > 7     # tired OR stressed (or both)
!(sleep < 7)               # NOT tired

# What it does:
#   - The first two lines store sleep and stress for four students, in the
#     same order.
#   - & needs both to be true. Only student 1 is tired and stressed.
#   - | needs at least one. Students 1, 3 and 4 qualify.
#   - ! flips every answer.

grade <- c(6, 7, 8, 6)
grade == 7 | 8

grade == 7 | grade == 8
grade %in% c(7, 8)

# What it does:
#   - Line 1 asks two complete questions and joins them with "or."
#   - Line 2 asks once: is the grade in this list?

# Function nesting ------------------------------------------------------

round(mean(c(7, 6.5, 8.2)), 1)

# What it does:
#   The order R works in:
#   1. c(7, 6.5, 8.2) makes the three values.
#   2. mean(...) averages them: 7.2333.
#   3. round(..., 1) rounds that to 7.2.

x <- c(4, 9, 16, 25)
round(sqrt(sum(sort(x))), 2)

# What it does:
#   Reading from the inside: sort(x) puts them in order, sum() adds them (54),
#   sqrt() takes the square root, and round(..., 2) keeps two decimals.

# The pipe operator -----------------------------------------------------

library(tidyverse)

x %>% sum()

# What it does:
#   - library(tidyverse) makes %>% available. Without it, you get could not
#     find function "%>%".
#   - x %>% sum() means "take x, and then add it up." It's the same as sum(x).

# One piece of code, several lines --------------------------------------

round(sqrt(sum(sort(x))), 2)

step1 <- sort(x)
step2 <- sum(step1)
step3 <- sqrt(step2)
round(step3, 2)

# What it does:
#   Each line stores a result, and the next line uses it. It's easy to follow,
#   but step1, step2 and step3 are clutter you'll never use again.

x %>%
  sort() %>%
  sum() %>%
  sqrt() %>%
  round(2)

# What it does:
#   - x %>%: start with x, and then…
#   - sort() %>%: put it in order, and then…
#   - sum() %>%: add it up, and then…
#   - sqrt() %>%: take the square root, and then…
#   - round(2): round to 2 decimals. There's no pipe here, so this is the end.
#   Each step works on the result of the line above it. That's why sort(),
#   sum() and sqrt() have nothing in their parentheses: the value arrives
#   through the pipe.

# How to lay it out -----------------------------------------------------

# Running and fixing it -------------------------------------------------

x %>%
  sort() %>%
  sum() %>%
  # sqrt() %>%
  round(2)

# What it does:
#   The # turns the sqrt() line into a comment, so R goes straight from sum()
#   to round(). Delete the # to bring the step back.

# Saving the result -----------------------------------------------------

answer <- x %>%
  sum() %>%
  sqrt()

answer

# What it does:
#   - answer <- stores whatever comes out of the last step.
#   - Nothing prints until you type answer on its own line.

# The other pipe you'll see: |> -----------------------------------------

c(7, 6, 8) %>% mean()
c(7, 6, 8) |> mean()

# What it does:
#   Both lines send three numbers into mean(). Only the symbol is different.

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
