# Chapter 6: Data manipulation with dplyr
# Open R-Training.Rproj first, so the paths to the data folder work.
# Run one line at a time with Ctrl + Enter (Mac: Cmd + Return).

library(tidyverse)

library(tidyverse)
survey <- read_csv("data/clean_survey.csv")

# select(): pick columns ------------------------------------------------

survey %>%
  select(student_id, grade, sleep_hours) %>%
  head(4)

survey %>% select(-student_name, -survey_date) %>% names()
survey %>% select(student_id, starts_with("stress")) %>% names()
survey %>% select(where(is.numeric)) %>% names()

# filter(): pick rows ---------------------------------------------------

survey %>%
  filter(grade == 8, sleep_hours < 6) %>%
  select(student_id, grade, sleep_hours, stress_fall)

survey %>%
  filter(home_language %in% c("Tagalog", "Vietnamese")) %>%
  nrow()

survey %>%
  filter(between(gpa, 3.5, 4)) %>%
  nrow()

# arrange(): sort rows --------------------------------------------------

survey %>%
  arrange(desc(stress_fall), sleep_hours) %>%
  select(student_id, stress_fall, sleep_hours) %>%
  head(5)

# mutate(): make columns ------------------------------------------------

survey %>%
  mutate(
    stress_change = stress_spring - stress_fall,
    short_sleep   = sleep_hours < 7
  ) %>%
  select(student_id, stress_fall, stress_spring,
         stress_change, short_sleep) %>%
  head(4)

survey <- survey %>%
  mutate(stress_change = stress_spring - stress_fall)

# group_by() and summarise() --------------------------------------------

survey %>%
  summarise(
    students   = n(),
    mean_sleep = mean(sleep_hours, na.rm = TRUE),
    sd_sleep   = sd(sleep_hours, na.rm = TRUE)
  )

survey %>%
  group_by(grade) %>%
  summarise(
    students    = n(),
    mean_sleep  = mean(sleep_hours, na.rm = TRUE),
    mean_stress = mean(stress_fall, na.rm = TRUE)
  )

survey %>%
  group_by(grade, in_program) %>%
  summarise(mean_change = mean(stress_change, na.rm = TRUE),
            .groups = "drop")

survey %>%
  summarise(mean_gpa = mean(gpa, na.rm = TRUE), .by = grade)

# across(): many columns at once ----------------------------------------

survey %>%
  group_by(in_program) %>%
  summarise(across(
    c(sleep_hours, stress_fall, stress_spring),
    \(x) mean(x, na.rm = TRUE)
  ))

survey %>%
  mutate(across(c(starts_with("stress"), gpa), round)) %>%
  select(student_id, starts_with("stress"), gpa) %>%
  head(3)

survey %>%
  summarise(across(
    c(sleep_hours, gpa),
    list(mean = \(x) mean(x, na.rm = TRUE),
         miss = \(x) sum(is.na(x)))
  ))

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

survey %>%
  filter(grade == 8) %>%
  summarise(mean_sleep = mean(sleep_hours, na.rm = TRUE),
            .by = in_program)

sleep_8th <- survey %>%
  filter(grade == 8) %>%
  summarise(mean_sleep = mean(sleep_hours, na.rm = TRUE),
            .by = in_program) %>%
  arrange(desc(mean_sleep))

sleep_8th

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
