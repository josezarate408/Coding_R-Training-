# Chapter 3: Data types and structures
# Open R-Training.Rproj first, so the paths to the data folder work.
# Run one line at a time with Ctrl + Enter (Mac: Cmd + Return).

library(tidyverse)

# Numeric, character, and logical data ----------------------------------

class(7.5)
class("Spanish")
class(TRUE)
class("7.5")

# Converting between types ----------------------------------------------

as.numeric("7.5")
as.character(7.5)
as.numeric(TRUE)

as.numeric("7 hrs")

# Vectors ---------------------------------------------------------------

sleep <- c(7, 6.5, 8, 5, 9)
sleep
length(sleep)
mean(sleep)

1:6
seq(0, 10, by = 2.5)
rep("Yes", times = 3)

c(7, 6.5, "eight")

# NA spreads ------------------------------------------------------------

stress <- c(4, 7, NA, 5)
mean(stress)
mean(stress, na.rm = TRUE)

is.na(stress)
stress == NA

# Factors ---------------------------------------------------------------

answer <- c("Often", "Never", "Sometimes", "Often", "Never")

table(answer)

answer_f <- factor(answer, levels = c("Never", "Sometimes", "Often"))
table(answer_f)
levels(answer_f)

grade_f <- factor(c("6", "8", "7", "8"), levels = c("8", "7", "6"))
as.numeric(grade_f)

as.numeric(as.character(grade_f))

# Matrices and lists ----------------------------------------------------

# Matrices --------------------------------------------------------------

m <- matrix(c(4, 5, 3, 7, 8, 6), nrow = 3,
            dimnames = list(c("Ana", "Luis", "Mei"), c("fall", "spring")))
m
m["Luis", "spring"]
rowMeans(m)

# Lists -----------------------------------------------------------------

student <- list(
  name  = "Ana Reyes",
  grade = 7,
  sleep = c(7, 6.5, 8)
)
student$name
student$sleep
mean(student$sleep)

# Data frames and tibbles -----------------------------------------------

df <- data.frame(
  name  = c("Ana", "Luis", "Mei", "Omar"),
  grade = c(7, 8, 6, 7),
  sleep = c(7, 5.5, 8, 6)
)
df

tb <- tibble(
  name  = c("Ana", "Luis", "Mei", "Omar"),
  grade = c(7, 8, 6, 7),
  sleep = c(7, 5.5, 8, 6)
)
tb

# Indexing and subsetting -----------------------------------------------

# From a vector ---------------------------------------------------------

sleep
sleep[2]            # by position
sleep[-1]           # everything except the first
sleep[sleep < 7]    # by a condition

# From a data frame -----------------------------------------------------

df$sleep
df[2, ]
df[df$sleep < 7, ]
df[df$grade == 7, c("name", "sleep")]

# [ ] and [[ ]] ---------------------------------------------------------

class(student["sleep"])
class(student[["sleep"]])

# Which structure is it? ------------------------------------------------

str(df)

# Your turn -------------------------------------------------------------

# Remove the # signs, fill in each ___, and run it. Solutions are on the website.

# 1. Build a table: Make a data frame called club with two columns: name (Kai, Nina, Samir) and visits (4, 0, 2). Then get the average of visits.
# club <- data.frame(
#   name   = ___,
#   visits = ___
# )
# avg <- mean(club___visits)
# avg

# 2. Pick the right rows: From df, keep the rows where stress is above 6, with only the columns name and stress.
# df <- data.frame(
#   name   = c("Ana", "Luis", "Mei", "Omar"),
#   grade  = c(7, 8, 6, 7),
#   stress = c(4, 9, 7, 5)
# )
# high <- df[___, ___]
# high

# 3. Put categories in order: Turn size into a factor called size_f with the order small, medium, large. Then count it.
# size <- c("large", "small", "medium", "small", "large", "small")
# size_f <- factor(size, levels = ___)
# table(size_f)
