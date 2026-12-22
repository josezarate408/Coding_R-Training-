# Chapter 10: Playground: the messy dataset
# Open R-Training.Rproj first, so the paths to the data folder work.
# Run one line at a time with Ctrl + Enter (Mac: Cmd + Return).

library(tidyverse)

# Get the files ---------------------------------------------------------

# What the columns mean -------------------------------------------------

# Mission 1: Be a detective ---------------------------------------------

# Mission 2: Clean it ---------------------------------------------------

# key <- read_csv("data/clean_survey.csv")
#
# nrow(mine)    # should be 240
#
# mine %>% anti_join(key, by = names(key))

library(tidyverse)
library(janitor)

mine <- read_csv("data/messy_survey.csv",
                 na = c("", "NA", "N/A", "-99", "unknown")) %>%
  clean_names() %>%
  rename(sleep_hours = sleep_hrs, screen_hours = screen_time) %>%
  drop_na(student_id) %>%
  filter(!str_detect(student_id, "TEST")) %>%
  mutate(
    student_id   = str_to_upper(student_id),
    student_name = str_to_title(str_squish(student_name)),
    school = str_to_title(str_squish(school)) %>%
      str_replace(" Ms$", " Middle") %>%
      str_replace("Oceanview", "Ocean View"),
    grade  = parse_number(str_replace(grade, "seven", "7")),
    gender = case_when(
      str_to_lower(gender) %in% c("girl", "f", "female") ~ "Girl",
      str_to_lower(gender) %in% c("boy", "m", "male") ~ "Boy",
      !is.na(gender) ~ "Nonbinary"
    ),
    home_language = str_to_title(home_language) %>%
      str_replace("^Spansh$", "Spanish") %>%
      str_replace("^Eng$", "English"),
    survey_date = as_date(
      parse_date_time(survey_date, c("ymd", "mdy"))),
    sleep_hours = parse_number(sleep_hours),
    in_program  = if_else(
      str_detect(str_to_lower(in_program), "^y"), "Yes", "No"),
    across(c(sleep_hours, screen_hours),
           \(x) if_else(x > 24, NA, x)),
    stress_fall = if_else(stress_fall > 10, NA, stress_fall),
    gpa         = if_else(gpa > 4, NA, gpa)
  ) %>%
  arrange(student_id, desc(survey_date)) %>%
  distinct(student_id, .keep_all = TRUE)

key <- read_csv("data/clean_survey.csv")
mine %>% anti_join(key, by = names(key))

# What it does:
#   You've met every line of this in Chapter 5. What's different is that it's
#   all one pipe, top to bottom:
#   - Read the file with the missing codes, then fix the names.
#   - Drop the blank row and the test rows.
#   - Fix each column inside one mutate(): text, grade, gender, language,
#     date, numbers, impossible values.
#   - Keep one row per student, the most recent.
#   - Compare with the key.
#   !is.na(gender) ~ "Nonbinary" works because it comes last. Anyone who gets
#   that far isn't a girl or a boy, and did answer.

# Mission 3: Answer questions -------------------------------------------

# 1
mine %>%
  summarise(stress = mean(stress_fall, na.rm = TRUE),
            .by = school) %>%
  arrange(desc(stress)) %>%
  head(2)

# 2
mine %>%
  drop_na(home_language) %>%
  count(grade, home_language) %>%
  slice_max(n, by = grade)

# 3
mine %>% filter(sleep_hours < 7, gpa >= 3.5) %>% nrow()

# 4
visits <- read_csv("data/counselor_visits.csv")
mine %>%
  mutate(visited = student_id %in% visits$student_id) %>%
  summarise(students = n(),
            stress   = mean(stress_fall, na.rm = TRUE),
            .by = visited)

# 5
visits %>%
  mutate(month = month(mdy(visit_date), label = TRUE)) %>%
  count(month, sort = TRUE) %>%
  head(2)

# What it does:
#   1. Average by school, sort from high to low, show the top two.
#   2. Count each language within each grade. slice_max(n, by = grade) keeps
#     the largest in each.
#   3. Filter on both conditions, then count the rows.
#   4. student_id %in% visits$student_id asks if the student appears in the
#     visits table. Then compare the two groups.
#   5. Turn the text into dates, take the month, count.

# Mission 4: Tell the story in one graph --------------------------------

mine %>%
  pivot_longer(starts_with("stress"), names_to = "season",
               names_prefix = "stress_", values_to = "stress") %>%
  summarise(stress = mean(stress, na.rm = TRUE),
            .by = c(in_program, season)) %>%
  ggplot(aes(x = season, y = stress,
             color = in_program, group = in_program)) +
  geom_line(linewidth = 1.2) +
  geom_point(size = 3) +
  scale_color_manual(values = c(No = "grey45",
                                Yes = "darkorange")) +
  coord_cartesian(ylim = c(1, 10)) +
  labs(title = "Stress fell for students in the program",
       x = NULL, y = "Average stress (1 to 10)",
       color = "In program?") +
  theme(legend.position = "bottom")

# What it does:
#   - pivot_longer() puts season in one column, and summarise() finds the
#     average for each group and season.
#   - group = in_program tells geom_line() which points to connect.
#   - coord_cartesian(ylim = c(1, 10)) shows the whole scale, so the change
#     doesn't look bigger than it is.

# Mission 5: Make an APA table ------------------------------------------

# Where to go next ------------------------------------------------------
