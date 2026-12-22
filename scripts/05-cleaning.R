# Chapter 5: Data cleaning
# Open R-Training.Rproj first, so the paths to the data folder work.
# Run one line at a time with Ctrl + Enter (Mac: Cmd + Return).

library(tidyverse)

library(tidyverse)
library(janitor)
raw <- read_csv("data/messy_survey.csv")

# Renaming variables ----------------------------------------------------

survey <- raw %>% clean_names()
names(survey)

survey <- survey %>%
  rename(
    sleep_hours  = sleep_hrs,
    screen_hours = screen_time
  )
names(survey)

# Missing values --------------------------------------------------------

# Find the disguises ----------------------------------------------------

mean(c(3, 4, -99))

# Tell R what counts as missing -----------------------------------------

raw <- read_csv("data/messy_survey.csv",
                na = c("", "NA", "N/A", "-99", "unknown"))

na_if(c(3, 4, -99), -99)

survey <- raw %>%
  clean_names() %>%
  rename(sleep_hours = sleep_hrs, screen_hours = screen_time)

survey %>%
  summarise(across(everything(), \(x) sum(is.na(x)))) %>%
  glimpse()

# Decide what to do -----------------------------------------------------

survey %>%
  filter(is.na(student_id) | str_detect(student_id, "TEST")) %>%
  select(student_id, student_name, sleep_hours)

survey <- survey %>%
  drop_na(student_id) %>%
  filter(!str_detect(student_id, "TEST"))
nrow(survey)

# Inconsistent text values ----------------------------------------------

survey <- survey %>%
  mutate(
    student_id   = str_to_upper(student_id),
    student_name = student_name %>% str_squish() %>% str_to_title(),
    school       = school %>% str_squish() %>% str_to_title()
  )

survey %>% count(school)

survey <- survey %>%
  mutate(
    school = school %>%
      str_replace(" Ms$", " Middle") %>%
      str_replace("Oceanview", "Ocean View")
  )

survey %>% count(school)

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

survey %>%
  tabyl(in_program) %>%
  adorn_pct_formatting()

# Incorrect data types --------------------------------------------------

parse_number(c("7 hrs", "6.5 hours", "Grade 8", "7th"))

survey %>% count(grade)

survey <- survey %>%
  mutate(
    grade       = str_replace(grade, "seven", "7"),
    grade       = parse_number(grade),
    sleep_hours = parse_number(sleep_hours)
  )

survey %>% count(grade)

raw %>% slice(1, 2, 7) %>% select(`Survey Date`)

survey <- survey %>%
  mutate(
    survey_date = parse_date_time(survey_date, orders = c("ymd", "mdy")),
    survey_date = as_date(survey_date)
  )

survey %>%
  summarise(first = min(survey_date), last = max(survey_date))

glimpse(survey)

# Duplicate observations ------------------------------------------------

nrow(survey)
survey <- survey %>% distinct()
nrow(survey)

survey %>%
  get_dupes(student_id) %>%
  select(student_id, survey_date, stress_spring, help_seeking) %>%
  arrange(student_id, survey_date)

survey <- survey %>%
  arrange(student_id, desc(survey_date)) %>%
  distinct(student_id, .keep_all = TRUE)

survey %>%
  summarise(rows = n(), students = n_distinct(student_id))

# Identifying and handling outliers -------------------------------------

# Find them -------------------------------------------------------------

survey %>%
  summarise(across(c(sleep_hours, screen_hours, stress_fall, gpa),
                   \(x) max(x, na.rm = TRUE)))

ggplot(survey, aes(x = sleep_hours)) +
  geom_boxplot(fill = "#459db9", alpha = 0.5) +
  labs(x = "Hours of sleep per night", y = NULL) +
  theme(axis.text.y = element_blank())

# Fix the impossible ones -----------------------------------------------

survey %>%
  filter(sleep_hours > 24 | screen_hours > 24 |
           stress_fall > 10 | gpa > 4) %>%
  select(student_id, sleep_hours, screen_hours, stress_fall, gpa)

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

# Save and check --------------------------------------------------------

# write_csv(survey, "data/my_clean_survey.csv")

key <- read_csv("data/clean_survey.csv")
survey %>% anti_join(key, by = names(key))

survey %>%
  summarise(
    one_row_each = n_distinct(student_id) == n(),
    grades_ok    = all(grade %in% 6:8),
    sleep_ok     = all(sleep_hours <= 24, na.rm = TRUE),
    six_schools  = n_distinct(school) == 6
  ) %>%
  glimpse()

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
