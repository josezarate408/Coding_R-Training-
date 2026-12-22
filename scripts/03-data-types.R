# Chapter 3: Data types and structures
# Open R-Training.Rproj first, so the paths to the data folder work.
# Run one line at a time with Ctrl + Enter (Mac: Cmd + Return).

library(tidyverse)

library(tidyverse)

# What it does:
#   This loads the tidyverse. It goes at the top of nearly every script you'll
#   write.

# Numeric, character, and logical data ----------------------------------

class(7.5)
class("Spanish")
class(TRUE)
class("7.5")

# What it does:
#   class() answers "what type is this?" Compare the first and last lines:
#   only the quotes differ, and so does the type.

# Converting between types ----------------------------------------------

as.numeric("7.5")
as.character(7.5)
as.numeric(TRUE)

# What it does:
#   as.numeric() and as.character() mean "turn this into a number" and "turn
#   this into text." TRUE becomes 1, and FALSE would become 0.

as.numeric("7 hrs")

# Vectors ---------------------------------------------------------------

sleep <- c(7, 6.5, 8, 5, 9)
sleep
length(sleep)
mean(sleep)

# What it does:
#   - Line 1 combines five numbers and stores them.
#   - length() counts how many there are.
#   - mean() averages them.

1:6
seq(0, 10, by = 2.5)
rep("Yes", times = 3)

# What it does:
#   - 1:6: every whole number from 1 to 6.
#   - seq(0, 10, by = 2.5): from 0 to 10 in steps of 2.5.
#   - rep("Yes", times = 3): repeat it 3 times.

c(7, 6.5, "eight")

# NA spreads ------------------------------------------------------------

stress <- c(4, 7, NA, 5)
mean(stress)
mean(stress, na.rm = TRUE)

# What it does:
#   - NA in line 1 marks one missing answer.
#   - mean(stress) gives NA, because one value is unknown.
#   - na.rm = TRUE is short for "NA remove: yes." R averages the three it has.

is.na(stress)
stress == NA

# What it does:
#   - is.na(stress) checks each value: is it missing? The third one is.
#   - stress == NA can't be answered, so every result is NA.

# Factors ---------------------------------------------------------------

answers <- tibble(
  reply = c("Often", "Never", "Sometimes", "Often", "Never")
)

answers %>% count(reply)

# What it does:
#   - tibble(reply = ...) makes a table with one column called reply.
#   - count(reply) lists each different answer, with how many times it appears
#     in a column called n.

answers <- answers %>%
  mutate(reply = factor(reply,
                        levels = c("Never", "Sometimes", "Often")))

answers %>% count(reply)
levels(answers$reply)

# What it does:
#   - mutate() changes a column in the table.
#   - factor(reply, levels = ...) turns the text into categories in the order
#     you typed.
#   - levels() shows that order.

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

# What it does:
#   - nrow = 3 arranges the six numbers in 3 rows.
#   - dimnames names the rows first, then the columns.
#   - m["Luis", "spring"] means row Luis, column spring.
#   - rowMeans(m) averages across each row.

# Lists -----------------------------------------------------------------

student <- list(
  name  = "Ana Reyes",
  grade = 7,
  sleep = c(7, 6.5, 8)
)
student$name
student$sleep
mean(student$sleep)

# What it does:
#   - list() stores three pieces with names. They have different types and
#     lengths, and that's fine.
#   - student$name means "from student, get the piece called name."
#   - mean(student$sleep) gets the three numbers, then averages them.

# Data frames and tibbles -----------------------------------------------

students <- tibble(
  name  = c("Ana", "Luis", "Mei", "Omar"),
  grade = c(7, 8, 6, 7),
  sleep = c(7, 5.5, 8, 6)
)
students

# What it does:
#   - Each line inside tibble() makes one column: the name, =, and its values.
#   - Every column needs the same number of values. The first value in each
#     one belongs to Ana.

tribble(
  ~name,  ~visits,
  "Ana",  3,
  "Luis", 0
)

# What it does:
#   - ~ marks the column names in the first row.
#   - After that, type the values row by row. The commas do the separating,
#     and the extra spaces are only for looks.

# Indexing and subsetting -----------------------------------------------

# With the tidyverse ----------------------------------------------------

students %>% pull(sleep)              # one column, as a vector
students %>% slice(2)                 # rows by position
students %>% filter(sleep < 7)        # rows by a condition
students %>% select(name, sleep)      # columns by name

# What it does:
#   Every line starts with "take students, and then."
#   - pull(sleep) takes the column out of the table, as plain values.
#   - slice(2) keeps the 2nd row.
#   - filter(sleep < 7) keeps the rows where that's true.
#   - select(name, sleep) keeps those two columns.

# With brackets ---------------------------------------------------------

sleep
sleep[2]            # by position
sleep[-1]           # everything except the first
sleep[sleep < 7]    # by a condition

# What it does:
#   - sleep[2] keeps position 2.
#   - sleep[-1]: the minus sign means "all but."
#   - sleep[sleep < 7] reads as "sleep, where sleep is under 7."

students %>%
  filter(grade == 7) %>%
  select(name, sleep)

students[students$grade == 7, c("name", "sleep")]

# [ ] and [[ ]] ---------------------------------------------------------

class(student["sleep"])
class(student[["sleep"]])

# What it does:
#   - Single brackets hand back a small list that still has sleep inside.
#   - Double brackets open it and hand back the numbers.

# Which structure is it? ------------------------------------------------

glimpse(students)

# What it does:
#   glimpse() prints one line per column: its name, its type in < >, and the
#   first few values.

# Your turn -------------------------------------------------------------

# Remove the # signs, fill in each ___, and run it. Solutions are on the website.

# 1. Build a table: Make a tibble called club with two columns: name (Kai, Nina, Samir) and visits (4, 0, 2). Then get the average of visits.
# library(tidyverse)
#
# club <- tibble(
#   name   = ___,
#   visits = ___
# )
# avg <- mean(club___visits)
# avg

# 2. Pick the right rows: From students, keep the rows where stress is above 6, with only the columns name and stress.
# library(tidyverse)
#
# students <- tibble(
#   name   = c("Ana", "Luis", "Mei", "Omar"),
#   grade  = c(7, 8, 6, 7),
#   stress = c(4, 9, 7, 5)
# )
# high <- students %>%
#   ___(stress > 6) %>%
#   ___(name, stress)
# high

# 3. Put categories in order: Turn size into a factor called size_f with the order small, medium, large. Then count it.
# size <- c("large", "small", "medium", "small", "large", "small")
# size_f <- factor(size, levels = ___)
# table(size_f)
