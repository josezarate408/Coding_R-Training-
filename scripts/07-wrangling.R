# Chapter 7: Advanced data wrangling
# Open R-Training.Rproj first, so the paths to the data folder work.
# Run one line at a time with Ctrl + Enter (Mac: Cmd + Return).

library(tidyverse)

library(tidyverse)
survey  <- read_csv("data/clean_survey.csv")
schools <- read_csv("data/schools.csv")
visits  <- read_csv("data/counselor_visits.csv")

schools
head(visits, 4)

# What it does:
#   Three files, three tables. schools is small enough to print whole, and
#   head(visits, 4) shows only the top of the other.

# Joining datasets ------------------------------------------------------

survey %>%
  left_join(schools, by = "school") %>%
  select(student_id, school, city, counselors) %>%
  head(4)

# What it does:
#   - survey comes in through the pipe, so it's the main (left) table.
#   - schools is the table we look things up in.
#   - by = "school" is the column to match on.

# Which join? -----------------------------------------------------------

nrow(survey)
survey %>% left_join(schools, by = "school") %>% nrow()
survey %>% inner_join(schools, by = "school") %>% nrow()

# What it does:
#   Each line counts rows: before any join, after a left join, and after an
#   inner join.

survey %>%
  anti_join(schools, by = "school") %>%
  count(school)

# What it does:
#   Keep the students whose school is not in schools, then count them by
#   school.

# When one row matches many ---------------------------------------------

survey %>%
  left_join(visits, by = "student_id") %>%
  nrow()

# What it does:
#   Join the visits and count the rows. A student with three visits now takes
#   up three rows.

visit_counts <- visits %>%
  summarise(n_visits = n(), total_minutes = sum(minutes),
            .by = student_id)

survey_plus <- survey %>%
  left_join(visit_counts, by = "student_id") %>%
  mutate(n_visits = replace_na(n_visits, 0))

nrow(survey_plus)
survey_plus %>% count(n_visits)

# What it does:
#   What each part does:
#   - visit_counts has one row per student who visited.
#   - After the join, students with no visits have NA. Here we know what that
#     means, zero visits, so replace_na() is fair.
#   - The row count is still 240. Check that after every join.

# Reshaping data --------------------------------------------------------

wide <- survey %>%
  select(student_id, stress_fall, stress_spring) %>%
  head(3)
wide

# What it does:
#   Keep the ID and the two stress columns, and only the first 3 students, so
#   the next steps are easy to follow.

# pivot_longer(): wide to long ------------------------------------------

long <- wide %>%
  pivot_longer(
    cols         = c(stress_fall, stress_spring),
    names_to     = "season",
    names_prefix = "stress_",
    values_to    = "stress"
  )
long

# What it does:
#   The arguments:
#   - cols: which columns to stack.
#   - names_to: the new column that holds the old column names.
#   - names_prefix: text to remove from those names, so stress_fall becomes
#     fall.
#   - values_to: the new column that holds the values.

# pivot_wider(): long to wide -------------------------------------------

long %>%
  pivot_wider(names_from = season, values_from = stress)

# What it does:
#   - names_from = season: the values in season become column names.
#   - values_from = stress: the numbers that fill them.

survey %>%
  count(school, in_program) %>%
  pivot_wider(names_from = in_program, values_from = n)

# What it does:
#   - count(school, in_program) gives a row for each school and answer.
#   - pivot_wider() then moves No and Yes into columns of their own, filled
#     with the counts.

# Conditional transformations -------------------------------------------

survey <- survey %>%
  mutate(
    support = case_when(
      is.na(stress_fall) | is.na(sleep_hours) ~ "Unknown",
      stress_fall >= 8 & sleep_hours < 7      ~ "Reach out first",
      stress_fall >= 8 | sleep_hours < 7      ~ "Check in",
      .default = "No flag"
    )
  )
survey %>% count(support)

# What it does:
#   - is.na(...) | is.na(...): if either answer is missing, we can't say.
#   - & in the second rule needs both signs. | in the third needs only one.
#   - .default catches everyone else.

# Compare each person to their group ------------------------------------

survey %>%
  group_by(school) %>%
  mutate(
    school_mean = mean(stress_fall, na.rm = TRUE),
    vs_school   = stress_fall - school_mean
  ) %>%
  ungroup() %>%
  select(student_id, stress_fall, school_mean, vs_school) %>%
  head(4)

# What it does:
#   - group_by(school) makes the piles.
#   - mean() inside mutate() gives the average of that student's school,
#     repeated on every row.
#   - vs_school is how far the student is from it. Above 0 means more stressed
#     than the school's average.

# Working with dates ----------------------------------------------------

ymd("2026-03-12")
mdy("03/12/2026")
mdy("March 12, 2026")
dmy("12-03-2026")

# What it does:
#   The letters are the order: year, month, day. Slashes, dashes and month
#   names all work.

visits <- visits %>%
  mutate(visit_date = mdy(visit_date))
class(visits$visit_date)

# What it does:
#   - mdy() reads the text as month/day/year.
#   - class() confirms that it's a Date now.

visits <- visits %>%
  mutate(
    month   = month(visit_date, label = TRUE),
    weekday = wday(visit_date, label = TRUE)
  )
visits %>% select(visit_date, month, weekday) %>% head(3)
visits %>% count(month)

# What it does:
#   - month() and wday() pull out the month and the day of the week.
#   - label = TRUE gives names like Sep and Tue. Without it, you'd get
#     numbers.

as.numeric(ymd("2026-03-20") - ymd("2026-03-02"))
ymd("2026-03-02") + days(14)

visits %>%
  filter(visit_date >= ymd("2026-02-01")) %>%
  nrow()

# What it does:
#   - Subtracting two dates gives the days between them, and as.numeric()
#     keeps just the number.
#   - + days(14) moves the date two weeks later.
#   - Dates work in filter() like numbers do: later is greater.

# Working with strings --------------------------------------------------

# Split a column --------------------------------------------------------

survey %>%
  separate_wider_delim(student_name, delim = ", ",
                       names = c("last_name", "first_name")) %>%
  select(student_id, last_name, first_name) %>%
  head(3)

# What it does:
#   - delim = ", ": cut the text at the comma and space.
#   - names = c(...): what to call the two pieces, in order.

visits <- visits %>%
  separate_wider_delim(topic, delim = " - ",
                       names = c("area", "detail"))
visits %>% count(area, sort = TRUE)

# What it does:
#   The same tool with a different place to cut. "Stress - exams" becomes
#   Stress and exams. sort = TRUE puts the biggest count first.

# Join text together ----------------------------------------------------

survey %>%
  mutate(label = str_c("Grade ", grade, ", ", school)) %>%
  select(student_id, label) %>%
  head(3)

# What it does:
#   str_c() glues its pieces together in order. Text in quotes is used as it
#   is, and grade and school are filled in for each student.

# Find and pull out patterns --------------------------------------------

visits %>% count(referral)

visits %>%
  mutate(
    source  = str_extract(referral, "^[a-z]+"),
    teacher = str_extract(referral, "(Ms|Mr)\\. [A-Za-z]+")
  ) %>%
  count(source, teacher)

# What it does:
#   The odd-looking text is a regular expression, a way to describe a pattern:
#   - ^ is the start of the text. $ is the end.
#   - [a-z]+ is one or more lowercase letters.
#   - (Ms|Mr) is either one.
#   - \\. is a real period. On its own, . means "any character."
#   So the second pattern says: Ms or Mr, a period, a space, then letters.

# Putting it together ---------------------------------------------------

survey_plus %>%
  left_join(schools, by = "school") %>%
  filter(!is.na(city)) %>%
  mutate(visited = n_visits > 0) %>%
  summarise(
    students    = n(),
    pct_visited = round(mean(visited) * 100),
    .by         = city
  ) %>%
  arrange(desc(pct_visited))

# Your turn -------------------------------------------------------------

# Remove the # signs, fill in each ___, and run it. Solutions are on the website.

# 1. Join two tables: Add the school details to every student without losing anyone. Then store the number of students who have no city in no_city.
# library(tidyverse)
# survey  <- read_csv("data/clean_survey.csv")
# schools <- read_csv("data/schools.csv")
#
# joined <- survey %>% ___(schools, by = ___)
# no_city <- sum(is.na(joined$___))
# no_city

# 2. Make it long: Reshape w so there is one row per student per quiz, with columns name, quiz and score.
# library(tidyverse)
# w <- tibble(name  = c("Ana", "Luis"),
#             quiz1 = c(8, 6),
#             quiz2 = c(9, 7))
#
# l <- w %>%
#   pivot_longer(cols = ___, names_to = ___, values_to = ___)
# l

# 3. Dates and strings: Turn when into a real date, then pull the room number out of note as a number.
# library(tidyverse)
# v <- tibble(when = c("10/05/2025", "11/20/2025"),
#             note = c("Met in room 12", "Room 204, walk-in"))
#
# v <- v %>%
#   mutate(when = ___(when),
#          room = as.numeric(str_extract(note, ___)))
# v
