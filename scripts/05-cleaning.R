# Chapter 5: Data cleaning
# Open R-Training.Rproj first, so the paths to the data folder work.
# Run one line at a time with Ctrl + Enter (Mac: Cmd + Return).

library(tidyverse)

library(tidyverse)
library(janitor)
raw <- read_csv("data/messy_survey.csv")

# What it does:
#   Load the two packages, then read the file and store it as raw, the copy we
#   never change.

# Renaming variables ----------------------------------------------------

survey <- raw %>% clean_names()
names(survey)

# What it does:
#   - clean_names() rewrites every column name. The data doesn't change.
#   - We store the result as survey, so raw stays as it was.

survey <- survey %>%
  rename(
    sleep_hours  = sleep_hrs,
    screen_hours = screen_time
  )
names(survey)

# What it does:
#   - survey <- survey %>% means "take survey, change it, and save it under
#     the same name." You'll see this first line all through the chapter.
#   - In rename(), the new name is on the left.

# Missing values --------------------------------------------------------

# Find the disguises ----------------------------------------------------

mean(c(3, 4, -99))

# What it does:
#   The average of 3, 4 and -99. R has no idea that -99 is a code.

# Tell R what counts as missing -----------------------------------------

raw <- read_csv("data/messy_survey.csv",
                na = c("", "NA", "N/A", "-99", "unknown"))

# What it does:
#   na = c(...) lists every way "no answer" was written. The first one, "", is
#   an empty cell.

na_if(c(3, 4, -99), -99)

# What it does:
#   na_if(values, code): wherever a value equals the code, put NA.

survey <- raw %>%
  clean_names() %>%
  rename(sleep_hours = sleep_hrs, screen_hours = screen_time)

survey %>%
  summarise(across(everything(), \(x) sum(is.na(x)))) %>%
  glimpse()

# What it does:
#   - The first pipe cleans the names, renames two of them, and stores the
#     result.
#   - The second counts the missing values in each column, with the recipe
#     from Chapter 4.

# Decide what to do -----------------------------------------------------

survey %>%
  filter(is.na(student_id) | str_detect(student_id, "TEST")) %>%
  select(student_id, student_name, sleep_hours)

survey <- survey %>%
  drop_na(student_id) %>%
  filter(!str_detect(student_id, "TEST"))
nrow(survey)

# What it does:
#   What's new here:
#   - str_detect(student_id, "TEST") asks "does this text contain TEST?"
#   - ! turns it around, so filter() keeps the rows that do not contain it.

# Inconsistent text values ----------------------------------------------

survey <- survey %>%
  mutate(
    student_id   = str_to_upper(student_id),
    student_name = student_name %>% str_squish() %>% str_to_title(),
    school       = school %>% str_squish() %>% str_to_title()
  )

survey %>% count(school)

# What it does:
#   - Each line in mutate() says "this column becomes…".
#   - str_to_upper() turns s040 into S040.
#   - str_squish() removes extra spaces, and then str_to_title() fixes the
#     capitals.
#   - count(school) at the end checks the result.

survey <- survey %>%
  mutate(
    school = school %>%
      str_replace(" Ms$", " Middle") %>%
      str_replace("Oceanview", "Ocean View")
  )

survey %>% count(school)

# What it does:
#   - str_replace(" Ms$", " Middle"): find this, put that. The school name
#     arrives through the pipe.
#   - The second str_replace() works on the result of the first.

# Recoding values -------------------------------------------------------

survey %>% count(gender)

survey <- survey %>%
  mutate(
    gender = case_when(
      str_to_lower(gender) %in% c("girl", "f", "female") ~ "Girl",
      str_to_lower(gender) %in% c("boy", "m", "male")    ~ "Boy",
      str_to_lower(gender) %in% c("nonbinary", "non-binary", "nb") ~ "Nonbinary"
    )
  )

survey %>% count(gender)

# What it does:
#   How to read it:
#   - Left of ~ is a question. Right of ~ is the value to use when the answer
#     is TRUE.
#   - R goes from top to bottom and stops at the first match.
#   - Anything that matches no line becomes NA. Use .default = gender to keep
#     the original value instead.
#   - str_to_lower() means we don't have to list Girl, girl and GIRL
#     separately.

survey <- survey %>%
  mutate(
    home_language = str_to_title(home_language),
    home_language = case_when(
      home_language == "Spansh" ~ "Spanish",
      home_language == "Eng"    ~ "English",
      .default = home_language
    ),
    in_program = case_when(
      str_to_lower(in_program) %in% c("yes", "y") ~ "Yes",
      str_to_lower(in_program) %in% c("no", "n")  ~ "No"
    )
  )

survey %>% count(home_language)

# What it does:
#   - home_language is changed twice. The second change starts from the result
#     of the first.
#   - home_language == "Spansh" ~ "Spanish": if it says this, use that.
#   - .default = home_language leaves every other language as it is.
#   - For in_program, making it lowercase first means "yes" also catches Yes
#     and YES.

survey %>%
  tabyl(in_program) %>%
  adorn_pct_formatting()

# What it does:
#   - tabyl() counts each answer and works out its share of the total.
#   - adorn_pct_formatting() turns 0.542 into 54.2%.

# Incorrect data types --------------------------------------------------

parse_number(c("7 hrs", "6.5 hours", "Grade 8", "7th"))

# What it does:
#   From each piece of text, parse_number() keeps the number and drops the
#   rest.

survey %>% count(grade)

survey <- survey %>%
  mutate(
    grade       = str_replace(grade, "seven", "7"),
    grade       = parse_number(grade),
    sleep_hours = parse_number(sleep_hours)
  )

survey %>% count(grade)

# What it does:
#   - The first count() shows the problem, and the last one shows that it's
#     fixed.
#   - str_replace(grade, "seven", "7"): in the grade column, swap the word for
#     the digit.
#   - parse_number() then turns the text into real numbers. The type in the
#     last table is <dbl>.

raw %>% slice(1, 2, 7) %>% select(`Survey Date`)

survey <- survey %>%
  mutate(
    survey_date = parse_date_time(survey_date, orders = c("ymd", "mdy")),
    survey_date = as_date(survey_date)
  )

survey %>%
  summarise(first = min(survey_date), last = max(survey_date))

# What it does:
#   - slice(1, 2, 7) picks three rows that show the three styles.
#   - orders = c("ymd", "mdy"): try year-month-day, then month-day-year.
#   - as_date() drops the time of day, which parse_date_time() adds.
#   - min() and max() of a date column are the earliest and latest days.

glimpse(survey)

# What it does:
#   Check the type in the middle of each line: <dbl> for numbers, <date> for
#   the date, <chr> for text.

# Duplicate observations ------------------------------------------------

nrow(survey)
survey <- survey %>% distinct()
nrow(survey)

# What it does:
#   Count the rows, drop the exact copies, count again. The difference is how
#   many were dropped: 6.

survey %>%
  get_dupes(student_id) %>%
  select(student_id, survey_date, stress_spring, help_seeking) %>%
  arrange(student_id, survey_date)

# What it does:
#   - get_dupes(student_id) keeps only the students who appear more than once.
#   - select() keeps the columns worth comparing.
#   - arrange() puts each student's rows together, earliest first.

survey <- survey %>%
  arrange(student_id, desc(survey_date)) %>%
  distinct(student_id, .keep_all = TRUE)

survey %>%
  summarise(rows = n(), students = n_distinct(student_id))

# What it does:
#   What each part does:
#   - arrange() sorts by student, newest date first (desc() means descending).
#   - distinct(student_id, ...) keeps the first row for each student, which is
#     now the newest.
#   - .keep_all = TRUE keeps the other columns too. Without it, you'd be left
#     with only student_id.

# Identifying and handling outliers -------------------------------------

# Find them -------------------------------------------------------------

survey %>%
  summarise(across(c(sleep_hours, screen_hours, stress_fall, gpa),
                   \(x) max(x, na.rm = TRUE)))

# What it does:
#   - across(c(...), ...) does the same job to each of the four columns.
#   - \(x) max(x, na.rm = TRUE) is the job: find the largest value and ignore
#     the missing ones.

ggplot(survey, aes(x = sleep_hours)) +
  geom_boxplot(fill = "#459db9", alpha = 0.5) +
  labs(x = "Hours of sleep per night", y = NULL) +
  theme(axis.text.y = element_blank())

# What it does:
#   - aes(x = sleep_hours) puts sleep on the horizontal axis.
#   - geom_boxplot() draws the box. fill is its color, and alpha makes it see-
#     through.
#   - labs() writes the axis label, and theme() hides the numbers on the side,
#     which mean nothing here.
#   Chapter 8 covers all of this.

# Fix the impossible ones -----------------------------------------------

survey %>%
  filter(sleep_hours > 24 | screen_hours > 24 |
           stress_fall > 10 | gpa > 4) %>%
  select(student_id, sleep_hours, screen_hours, stress_fall, gpa)

# What it does:
#   | means "or." A row is kept if any of the four values is impossible. Then
#   select() shows only the columns in question.

survey <- survey %>%
  mutate(
    sleep_hours  = if_else(sleep_hours > 24, NA, sleep_hours),
    screen_hours = if_else(screen_hours > 24, NA, screen_hours),
    stress_fall  = if_else(stress_fall > 10, NA, stress_fall),
    gpa          = if_else(gpa > 4, NA, gpa)
  )

survey %>%
  summarise(lowest  = min(sleep_hours, na.rm = TRUE),
            highest = max(sleep_hours, na.rm = TRUE))

# What it does:
#   - Each line asks a question about one column. If the answer is yes, the
#     value becomes NA. If not, it stays the same.
#   - The last part checks the smallest and largest values that are left.

# Flag the unusual ones -------------------------------------------------

fences <- survey %>%
  summarise(
    q1   = quantile(sleep_hours, 0.25, na.rm = TRUE),
    q3   = quantile(sleep_hours, 0.75, na.rm = TRUE),
    low  = q1 - 1.5 * (q3 - q1),
    high = q3 + 1.5 * (q3 - q1)
  )
fences

survey %>%
  filter(sleep_hours < fences$low | sleep_hours > fences$high) %>%
  select(student_id, sleep_hours, stress_fall)

# What it does:
#   - quantile(x, 0.25) is the value that a quarter of the students fall
#     below, and 0.75 is the same for three quarters.
#   - low and high are the limits. You can use q1 and q3 right after making
#     them.
#   - fences$low gets that number out of the small table.

# Save and check --------------------------------------------------------

# write_csv(survey, "data/my_clean_survey.csv")

# What it does:
#   First the table to save, then the file to create. The new name keeps the
#   original safe.

key <- read_csv("data/clean_survey.csv")
survey %>% anti_join(key, by = names(key))

# What it does:
#   - names(key) lists all the columns, so a row has to match on every one.
#   - anti_join() keeps the rows of survey that don't match. An empty table is
#     what we want.

survey %>%
  summarise(
    one_row_each = n_distinct(student_id) == n(),
    grades_ok    = all(grade %in% 6:8),
    sleep_ok     = all(sleep_hours <= 24, na.rm = TRUE),
    six_schools  = n_distinct(school) == 6
  ) %>%
  glimpse()

# What it does:
#   Each line is a yes-or-no question about the whole table.
#   - n_distinct(student_id) == n(): are there as many different IDs as rows?
#   - all(...): is it true for every student?

# Your turn -------------------------------------------------------------

# Remove the # signs, fill in each ___, and run it. Solutions are on the website.

# 1. Fix messy text: Clean city so that it holds only two different values, Salinas and Marina.
# library(tidyverse)
# d <- tibble(city = c("Salinas", " salinas", "MARINA", "Marina ", "SALINAS"))
#
# d <- d %>%
#   mutate(city = city %>% ___() %>% ___())
# d %>% count(city)

# 2. Recode with case_when(): Make a column sleep_group: "Short" for under 7 hours, "Enough" for 7 or more. Missing sleep should stay NA.
# library(tidyverse)
# d <- tibble(sleep = c(5, 7, NA, 6.5, 9))
#
# d <- d %>%
#   mutate(sleep_group = case_when(
#     ___ ~ "Short",
#     ___ ~ "Enough"
#   ))
# d

# 3. Numbers trapped in text: Turn minutes into numbers, change the impossible value (over 1440, the minutes in a day) to NA, and find the average.
# library(tidyverse)
# d <- tibble(minutes = c("30 min", "45", "9999", "60 min"))
#
# d <- d %>%
#   mutate(
#     minutes = ___(minutes),
#     minutes = if_else(minutes > ___, NA, minutes)
#   )
# avg <- mean(d$minutes, ___)
# avg
