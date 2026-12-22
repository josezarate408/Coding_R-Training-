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

# Joining datasets ------------------------------------------------------

survey %>%
  left_join(schools, by = "school") %>%
  select(student_id, school, city, counselors) %>%
  head(4)

# Which join? -----------------------------------------------------------

nrow(survey)
survey %>% left_join(schools, by = "school") %>% nrow()
survey %>% inner_join(schools, by = "school") %>% nrow()

survey %>%
  anti_join(schools, by = "school") %>%
  count(school)

# When one row matches many ---------------------------------------------

survey %>%
  left_join(visits, by = "student_id") %>%
  nrow()

visit_counts <- visits %>%
  summarise(n_visits = n(), total_minutes = sum(minutes),
            .by = student_id)

survey_plus <- survey %>%
  left_join(visit_counts, by = "student_id") %>%
  mutate(n_visits = replace_na(n_visits, 0))

nrow(survey_plus)
survey_plus %>% count(n_visits)

# Reshaping data --------------------------------------------------------

wide <- survey %>%
  select(student_id, stress_fall, stress_spring) %>%
  head(3)
wide

# pivot_longer(): wide to long ------------------------------------------

long <- wide %>%
  pivot_longer(
    cols         = c(stress_fall, stress_spring),
    names_to     = "season",
    names_prefix = "stress_",
    values_to    = "stress"
  )
long

# pivot_wider(): long to wide -------------------------------------------

long %>%
  pivot_wider(names_from = season, values_from = stress)

survey %>%
  count(school, in_program) %>%
  pivot_wider(names_from = in_program, values_from = n)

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

# Working with dates ----------------------------------------------------

ymd("2026-03-12")
mdy("03/12/2026")
mdy("March 12, 2026")
dmy("12-03-2026")

visits <- visits %>%
  mutate(visit_date = mdy(visit_date))
class(visits$visit_date)

visits <- visits %>%
  mutate(
    month   = month(visit_date, label = TRUE),
    weekday = wday(visit_date, label = TRUE)
  )
visits %>% select(visit_date, month, weekday) %>% head(3)
visits %>% count(month)

as.numeric(ymd("2026-03-20") - ymd("2026-03-02"))
ymd("2026-03-02") + days(14)

visits %>%
  filter(visit_date >= ymd("2026-02-01")) %>%
  nrow()

# Working with strings --------------------------------------------------

# Split a column --------------------------------------------------------

survey %>%
  separate_wider_delim(student_name, delim = ", ",
                       names = c("last_name", "first_name")) %>%
  select(student_id, last_name, first_name) %>%
  head(3)

visits <- visits %>%
  separate_wider_delim(topic, delim = " - ",
                       names = c("area", "detail"))
visits %>% count(area, sort = TRUE)

# Join text together ----------------------------------------------------

survey %>%
  mutate(label = str_c("Grade ", grade, ", ", school)) %>%
  select(student_id, label) %>%
  head(3)

# Find and pull out patterns --------------------------------------------

visits %>% count(referral)

visits %>%
  mutate(
    source  = str_extract(referral, "^[a-z]+"),
    teacher = str_extract(referral, "(Ms|Mr)\\. [A-Za-z]+")
  ) %>%
  count(source, teacher)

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
