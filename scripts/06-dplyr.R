# Chapter 6: Data manipulation with dplyr
# Open R-Training.Rproj first, so the paths to the data folder work.
# Run one line at a time with Ctrl + Enter (Mac: Cmd + Return).

library(tidyverse)

library(tidyverse)
survey <- read_csv("data/clean_survey.csv")

# What it does:
#   Load the tidyverse, read the clean file, store it as survey.

# select(): pick columns ------------------------------------------------

survey %>%
  select(student_id, grade, sleep_hours) %>%
  head(4)

# What it does:
#   Take survey, and then keep three columns, and then show the first 4 rows.
#   Nothing is stored, so survey still has all its columns.

survey %>% select(-student_name, -survey_date) %>% names()
survey %>% select(student_id, starts_with("stress")) %>% names()
survey %>% select(where(is.numeric)) %>% names()

# What it does:
#   Useful helpers:
#   - -name drops a column.
#   - starts_with(), ends_with(), contains() match names.
#   - where(is.numeric) picks every column of a type.
#   - grade:sleep_hours takes everything from one column through another.

# filter(): pick rows ---------------------------------------------------

survey %>%
  filter(grade == 8, sleep_hours < 6) %>%
  select(student_id, grade, sleep_hours, stress_fall)

# What it does:
#   - grade == 8, sleep_hours < 6: both have to be true.
#   - select() then keeps the columns you want to look at.

survey %>%
  filter(home_language %in% c("Tagalog", "Vietnamese")) %>%
  nrow()

survey %>%
  filter(between(gpa, 3.5, 4)) %>%
  nrow()

# What it does:
#   - %in% keeps students whose language is either of the two.
#   - between(gpa, 3.5, 4) is short for gpa >= 3.5 & gpa <= 4.
#   - nrow() counts the students who are left.

# arrange(): sort rows --------------------------------------------------

survey %>%
  arrange(desc(stress_fall), sleep_hours) %>%
  select(student_id, stress_fall, sleep_hours) %>%
  head(5)

# What it does:
#   - desc(stress_fall): highest stress first.
#   - sleep_hours: among students with equal stress, least sleep first.
#   - head(5): the top five.

# mutate(): make columns ------------------------------------------------

survey %>%
  mutate(
    stress_change = stress_spring - stress_fall,
    short_sleep   = sleep_hours < 7
  ) %>%
  select(student_id, stress_fall, stress_spring,
         stress_change, short_sleep) %>%
  head(4)

# What it does:
#   - stress_change subtracts one column from the other, row by row.
#   - short_sleep holds the answer to a question, so it's TRUE or FALSE.
#   - S004 has no spring score, so the change is NA too.

survey <- survey %>%
  mutate(stress_change = stress_spring - stress_fall)

# What it does:
#   The same calculation, but survey <- at the start saves it.

# group_by() and summarise() --------------------------------------------

survey %>%
  summarise(
    students   = n(),
    mean_sleep = mean(sleep_hours, na.rm = TRUE),
    sd_sleep   = sd(sleep_hours, na.rm = TRUE)
  )

# What it does:
#   - n() counts rows. It needs nothing inside the parentheses.
#   - mean() is the average, and sd() is the standard deviation, or how spread
#     out the values are.
#   - The names on the left are yours to choose.

survey %>%
  group_by(grade) %>%
  summarise(
    students    = n(),
    mean_sleep  = mean(sleep_hours, na.rm = TRUE),
    mean_stress = mean(stress_fall, na.rm = TRUE)
  )

# What it does:
#   The only new line is group_by(grade). Everything in summarise() is now
#   worked out three times, once per grade.

survey %>%
  group_by(grade, in_program) %>%
  summarise(mean_change = mean(stress_change, na.rm = TRUE),
            .groups = "drop")

# What it does:
#   3 grades × 2 program groups = 6 rows. Each number is the average change
#     for one of those groups.

survey %>%
  summarise(mean_gpa = mean(gpa, na.rm = TRUE), .by = grade)

# What it does:
#   .by = grade groups for this one step only, so there's nothing to drop
#   afterwards. (With .by, rows come out in the order the grades first
#   appear.)

# across(): many columns at once ----------------------------------------

survey %>%
  group_by(in_program) %>%
  summarise(across(
    c(sleep_hours, stress_fall, stress_spring),
    \(x) mean(x, na.rm = TRUE)
  ))

# What it does:
#   across() has two parts:
#   - Which columns? c(sleep_hours, ...), or a helper such as
#     starts_with("stress") or where(is.numeric).
#   - What to do to each? \(x) mean(x, na.rm = TRUE) is a small function with
#     no name. Read it as "take a column, call it x, and give back its mean."
#     Older code writes it as ~ mean(.x, na.rm = TRUE).

survey %>%
  mutate(across(c(starts_with("stress"), gpa), round)) %>%
  select(student_id, starts_with("stress"), gpa) %>%
  head(3)

# What it does:
#   - c(starts_with("stress"), gpa) picks the stress columns plus gpa.
#   - round has no parentheses, because we're handing over the function
#     itself, not running it yet.

survey %>%
  summarise(across(
    c(sleep_hours, gpa),
    list(mean = \(x) mean(x, na.rm = TRUE),
         miss = \(x) sum(is.na(x)))
  ))

# What it does:
#   - list(mean = ..., miss = ...) gives two jobs and a name for each.
#   - sum(is.na(x)) counts missing values.
#   - 2 columns × 2 jobs = 4 results.

# Combining multiple functions ------------------------------------------

survey %>%
  filter(stress_fall >= 7) %>%
  group_by(grade, in_program) %>%
  summarise(
    students    = n(),
    mean_change = round(mean(stress_change, na.rm = TRUE), 2),
    .groups     = "drop"
  ) %>%
  arrange(grade, in_program)

# Build it one line at a time -------------------------------------------

survey %>%
  filter(grade == 8) %>%
  nrow()

# What it does:
#   nrow() at the end is a temporary check: are there about as many 8th
#   graders as you expected? You'll take it off in the next step.

survey %>%
  filter(grade == 8) %>%
  summarise(mean_sleep = mean(sleep_hours, na.rm = TRUE),
            .by = in_program)

# What it does:
#   The first two lines haven't changed. summarise() takes the 8th graders
#   that filter() passed along and gives one row per group.

sleep_8th <- survey %>%
  filter(grade == 8) %>%
  summarise(mean_sleep = mean(sleep_hours, na.rm = TRUE),
            .by = in_program) %>%
  arrange(desc(mean_sleep))

sleep_8th

# What it does:
#   - sleep_8th <- goes on last, when the pipe does what you want.
#   - A long step such as summarise() can take two lines of its own. The comma
#     inside the parentheses tells R it isn't finished, so the pipe goes after
#     the closing ).

# Your turn -------------------------------------------------------------

# Remove the # signs, fill in each ___, and run it. Solutions are on the website.

# 1. Filter, select, arrange: Find 6th graders whose GPA is above 3.5. Keep only student_id and gpa, with the highest GPA first.
# library(tidyverse)
# survey <- read_csv("data/clean_survey.csv")
#
# top <- survey %>%
#   filter(___, ___) %>%
#   select(___) %>%
#   arrange(___)
# head(top)

# 2. Summarise by group: For each school, find the number of students (students) and the average sleep (avg_sleep). Put the school with the least sleep first.
# library(tidyverse)
# survey <- read_csv("data/clean_survey.csv")
#
# by_school <- survey %>%
#   group_by(___) %>%
#   summarise(
#     students  = ___,
#     avg_sleep = ___
#   ) %>%
#   arrange(___)
# by_school

# 3. Many columns with across(): For each grade, get the average of every column whose name starts with stress.
# library(tidyverse)
# survey <- read_csv("data/clean_survey.csv")
#
# stress_means <- survey %>%
#   group_by(grade) %>%
#   summarise(across(___, \(x) ___))
# stress_means
