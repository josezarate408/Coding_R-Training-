# Chapter 9: Playground: the messy dataset
# Open R-Training.Rproj first, so the paths to the data folder work.
# Run one line at a time with Ctrl + Enter (Mac: Cmd + Return).

library(tidyverse)

# Get the files ---------------------------------------------------------

# What the columns mean -------------------------------------------------

# Mission 1: Be a detective ---------------------------------------------

# Mission 2: Clean it ---------------------------------------------------

# key <- read_csv("data/clean_survey.csv")
#
# mine <- mine |> arrange(student_id)
# all.equal(as.data.frame(mine), as.data.frame(key))

library(tidyverse)

mine <- read_csv("data/messy_survey.csv",
                 na = c("", "NA", "N/A", "-99", "unknown")) |>
  set_names(c(
    "student_id", "student_name", "school", "grade", "gender",
    "home_language", "survey_date", "sleep_hours",
    "screen_hours", "stress_fall", "stress_spring",
    "help_seeking", "gpa", "in_program"
  )) |>
  drop_na(student_id) |>
  filter(!str_detect(student_id, "TEST")) |>
  mutate(
    student_id   = str_to_upper(student_id),
    student_name = str_to_title(str_squish(student_name)),
    school = str_to_title(str_squish(school)) |>
      str_replace(" Ms$", " Middle") |>
      str_replace("Oceanview", "Ocean View"),
    grade  = parse_number(str_replace(grade, "seven", "7")),
    gender = case_when(
      str_to_lower(gender) %in% c("girl", "f", "female") ~ "Girl",
      str_to_lower(gender) %in% c("boy", "m", "male") ~ "Boy",
      !is.na(gender) ~ "Nonbinary"
    ),
    home_language = str_to_title(home_language) |>
      str_replace("^Spansh$", "Spanish") |>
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
  ) |>
  arrange(student_id, desc(survey_date)) |>
  distinct(student_id, .keep_all = TRUE)

key <- read_csv("data/clean_survey.csv")
all.equal(as.data.frame(mine), as.data.frame(key))

# Mission 3: Answer questions -------------------------------------------

# 1
mine |>
  summarise(stress = mean(stress_fall, na.rm = TRUE),
            .by = school) |>
  arrange(desc(stress)) |>
  head(2)

# 2
mine |>
  drop_na(home_language) |>
  count(grade, home_language) |>
  slice_max(n, by = grade)

# 3
mine |> filter(sleep_hours < 7, gpa >= 3.5) |> nrow()

# 4
visits <- read_csv("data/counselor_visits.csv")
mine |>
  mutate(visited = student_id %in% visits$student_id) |>
  summarise(students = n(),
            stress   = mean(stress_fall, na.rm = TRUE),
            .by = visited)

# 5
visits |>
  mutate(month = month(mdy(visit_date), label = TRUE)) |>
  count(month, sort = TRUE) |>
  head(2)

# Mission 4: Tell the story in one graph --------------------------------

mine |>
  pivot_longer(starts_with("stress"), names_to = "season",
               names_prefix = "stress_", values_to = "stress") |>
  summarise(stress = mean(stress, na.rm = TRUE),
            .by = c(in_program, season)) |>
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

# Where to go next ------------------------------------------------------
