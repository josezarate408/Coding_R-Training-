# Chapter 5: Data cleaning
# Open R-Training.Rproj first, so the paths to the data folder work.
# Run one line at a time with Ctrl + Enter (Mac: Cmd + Return).

library(tidyverse)

library(tidyverse)
raw <- read_csv("data/messy_survey.csv")

# Renaming variables ----------------------------------------------------

survey <- raw |>
  rename(
    student_id    = `Student ID`,
    student_name  = `Student Name`,
    school        = School,
    grade         = GRADE,
    home_language = `Home Language`,
    survey_date   = `Survey Date`,
    sleep_hours   = `Sleep (hrs)`,
    screen_hours  = `screen time`,
    stress_fall   = `Stress Fall`,
    stress_spring = `Stress Spring`,
    help_seeking  = helpSeeking,
    gpa           = GPA,
    in_program    = `In Program?`
  )
names(survey)

# Missing values --------------------------------------------------------

# Find the disguises ----------------------------------------------------

mean(c(3, 4, -99))

# Tell R what counts as missing -----------------------------------------

raw <- read_csv("data/messy_survey.csv",
                na = c("", "NA", "N/A", "-99", "unknown"))

na_if(c(3, 4, -99), -99)

new_names <- names(survey)
survey <- raw |> set_names(new_names)

colSums(is.na(survey))

# Decide what to do -----------------------------------------------------

survey |>
  filter(is.na(student_id) | str_detect(student_id, "TEST")) |>
  select(student_id, student_name, sleep_hours)

survey <- survey |>
  drop_na(student_id) |>
  filter(!str_detect(student_id, "TEST"))
nrow(survey)

# Inconsistent text values ----------------------------------------------

survey <- survey |>
  mutate(
    student_id   = str_to_upper(student_id),
    student_name = student_name |> str_squish() |> str_to_title(),
    school       = school |> str_squish() |> str_to_title()
  )

survey |> count(school)

survey <- survey |>
  mutate(
    school = school |>
      str_replace(" Ms$", " Middle") |>
      str_replace("Oceanview", "Ocean View")
  )

survey |> count(school)

# Recoding values -------------------------------------------------------

survey |> count(gender)

survey <- survey |>
  mutate(
    gender = case_when(
      str_to_lower(gender) %in% c("girl", "f", "female") ~ "Girl",
      str_to_lower(gender) %in% c("boy", "m", "male")    ~ "Boy",
      str_to_lower(gender) %in% c("nonbinary", "non-binary", "nb") ~ "Nonbinary"
    )
  )

survey |> count(gender)

survey <- survey |>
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

survey |> count(home_language)
survey |> count(in_program)

# Incorrect data types --------------------------------------------------

parse_number(c("7 hrs", "6.5 hours", "Grade 8", "7th"))

survey |> count(grade)

survey <- survey |>
  mutate(
    grade       = str_replace(grade, "seven", "7"),
    grade       = parse_number(grade),
    sleep_hours = parse_number(sleep_hours)
  )

survey |> count(grade)

raw$`Survey Date`[c(1, 2, 7)]

survey <- survey |>
  mutate(
    survey_date = parse_date_time(survey_date, orders = c("ymd", "mdy")),
    survey_date = as_date(survey_date)
  )
range(survey$survey_date)

glimpse(survey)

# Duplicate observations ------------------------------------------------

nrow(survey)
survey <- survey |> distinct()
nrow(survey)

twice <- survey |> count(student_id) |> filter(n > 1)
twice

survey |>
  filter(student_id %in% twice$student_id) |>
  arrange(student_id, survey_date) |>
  select(student_id, survey_date, stress_spring, help_seeking)

survey <- survey |>
  arrange(student_id, desc(survey_date)) |>
  distinct(student_id, .keep_all = TRUE)

nrow(survey)
n_distinct(survey$student_id)

# Identifying and handling outliers -------------------------------------

# Find them -------------------------------------------------------------

survey |>
  select(sleep_hours, screen_hours, stress_fall, gpa) |>
  summary()

ggplot(survey, aes(x = sleep_hours)) +
  geom_boxplot(fill = "#459db9", alpha = 0.5) +
  labs(x = "Hours of sleep per night", y = NULL) +
  theme(axis.text.y = element_blank())

# Fix the impossible ones -----------------------------------------------

survey |>
  filter(sleep_hours > 24 | screen_hours > 24 |
           stress_fall > 10 | gpa > 4) |>
  select(student_id, sleep_hours, screen_hours, stress_fall, gpa)

survey <- survey |>
  mutate(
    sleep_hours  = if_else(sleep_hours > 24, NA, sleep_hours),
    screen_hours = if_else(screen_hours > 24, NA, screen_hours),
    stress_fall  = if_else(stress_fall > 10, NA, stress_fall),
    gpa          = if_else(gpa > 4, NA, gpa)
  )
summary(survey$sleep_hours)

# Flag the unusual ones -------------------------------------------------

q1  <- quantile(survey$sleep_hours, 0.25, na.rm = TRUE)
q3  <- quantile(survey$sleep_hours, 0.75, na.rm = TRUE)
iqr <- q3 - q1

survey |>
  filter(sleep_hours < q1 - 1.5 * iqr |
           sleep_hours > q3 + 1.5 * iqr) |>
  select(student_id, sleep_hours, stress_fall)

# Save and check --------------------------------------------------------

# write_csv(survey, "data/my_clean_survey.csv")

key <- read_csv("data/clean_survey.csv")
all.equal(as.data.frame(survey), as.data.frame(key))

stopifnot(
  n_distinct(survey$student_id) == nrow(survey),
  all(survey$grade %in% 6:8),
  all(survey$sleep_hours <= 24, na.rm = TRUE),
  n_distinct(survey$school) == 6
)

# Your turn -------------------------------------------------------------

# Remove the # signs, fill in each ___, and run it. Solutions are on the website.

# 1. Fix messy text: Clean city so that it holds only two different values, Salinas and Marina.
# library(dplyr)
# library(stringr)
# d <- tibble(city = c("Salinas", " salinas", "MARINA", "Marina ", "SALINAS"))
#
# d <- d |>
#   mutate(city = city |> ___() |> ___())
# d |> count(city)

# 2. Recode with case_when(): Make a column sleep_group: "Short" for under 7 hours, "Enough" for 7 or more. Missing sleep should stay NA.
# library(dplyr)
# d <- tibble(sleep = c(5, 7, NA, 6.5, 9))
#
# d <- d |>
#   mutate(sleep_group = case_when(
#     ___ ~ "Short",
#     ___ ~ "Enough"
#   ))
# d

# 3. Numbers trapped in text: Turn minutes into numbers, change the impossible value (over 1440, the minutes in a day) to NA, and find the average.
# library(dplyr)
# library(readr)
# d <- tibble(minutes = c("30 min", "45", "9999", "60 min"))
#
# d <- d |>
#   mutate(
#     minutes = ___(minutes),
#     minutes = if_else(minutes > ___, NA, minutes)
#   )
# avg <- mean(d$minutes, ___)
# avg
