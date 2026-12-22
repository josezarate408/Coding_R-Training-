# Chapter 9: Making APA tables
# Open R-Training.Rproj first, so the paths to the data folder work.
# Run one line at a time with Ctrl + Enter (Mac: Cmd + Return).

library(tidyverse)

# The parts of an APA table ---------------------------------------------

# How to write the numbers ----------------------------------------------

# Table 1: Descriptive statistics ---------------------------------------

library(tidyverse)
survey <- read_csv("data/clean_survey.csv")

descriptives <- survey %>%
  select(sleep_hours, screen_hours, stress_fall, stress_spring, gpa) %>%
  pivot_longer(everything(), names_to = "Measure",
               values_to = "value") %>%
  drop_na(value) %>%
  summarise(
    n  = n(),
    M  = mean(value),
    SD = sd(value),
    .by = Measure
  )
descriptives

table1 <- descriptives %>%
  mutate(
    Measure = case_when(
      Measure == "sleep_hours" ~ "Sleep (hours per night)",
      Measure == "screen_hours" ~ "Screen time (hours per day)",
      Measure == "stress_fall" ~ "Stress, fall",
      Measure == "stress_spring" ~ "Stress, spring",
      Measure == "gpa" ~ "GPA"
    ),
    across(c(M, SD), \(x) sprintf("%.2f", x))
  )
table1

# Styling it with flextable ---------------------------------------------

library(flextable)

flextable(table1) %>%
  border_remove() %>%
  hline_top(part = "header") %>%
  hline_bottom(part = "header") %>%
  hline_bottom(part = "body") %>%
  italic(j = c("n", "M", "SD"), part = "header") %>%
  align(align = "center", part = "all") %>%
  align(j = 1, align = "left", part = "all") %>%
  autofit()

# Let a function do the rest --------------------------------------------

source("scripts/apa_table.R")

apa1 <- table1 %>%
  apa_table(
    number = 1,
    title  = "Descriptive Statistics for Student Wellness Measures",
    note   = "Stress was rated from 1 (*low*) to 10 (*high*). GPA = grade point average."
  )
apa1

# Saving to Word --------------------------------------------------------

# save_as_docx(apa1, path = "table1.docx")

# save_as_docx(apa1, apa2, path = "all_tables.docx")

# Table 2: Who took part ------------------------------------------------

participants <- survey %>%
  mutate(grade = str_c("Grade ", grade)) %>%
  select(grade, gender, home_language) %>%
  pivot_longer(everything(), names_to = "variable",
               values_to = "Characteristic") %>%
  mutate(Characteristic = replace_na(Characteristic, "Not reported")) %>%
  count(variable, Characteristic) %>%
  mutate(percent = n / sum(n) * 100, .by = variable)
participants

headings <- tibble(
  variable       = c("gender", "grade", "home_language"),
  Characteristic = c("Gender", "Grade level", "Home language"),
  n = NA, percent = NA
)

table2 <- bind_rows(
  headings %>% mutate(is_heading = TRUE),
  participants %>% mutate(is_heading = FALSE)
) %>%
  arrange(variable, desc(is_heading)) %>%
  mutate(
    Characteristic = if_else(is_heading, Characteristic,
                             str_c("\u00a0\u00a0\u00a0", Characteristic)),
    n   = if_else(is_heading, "", as.character(n)),
    `%` = if_else(is_heading, "", sprintf("%.1f", percent))
  ) %>%
  select(Characteristic, n, `%`)

apa2 <- table2 %>%
  apa_table(
    number = 2,
    title  = "Characteristics of Participating Students",
    note   = "*N* = 240. Percentages may not total 100 because of rounding."
  )
apa2

# Table 3: Comparing two groups -----------------------------------------

long <- survey %>%
  select(in_program, stress_fall, stress_spring, help_seeking) %>%
  pivot_longer(-in_program, names_to = "Measure",
               values_to = "value") %>%
  drop_na(value)

means <- long %>%
  summarise(
    m_sd = sprintf("%.2f (%.2f)", mean(value), sd(value)),
    .by  = c(Measure, in_program)
  ) %>%
  pivot_wider(names_from = in_program, values_from = m_sd)
means

tests <- long %>%
  summarise(
    result = list(t.test(value ~ in_program)),
    .by    = Measure
  ) %>%
  mutate(
    t  = map_dbl(result, \(x) x$statistic),
    df = map_dbl(result, \(x) x$parameter),
    p  = map_dbl(result, \(x) x$p.value)
  ) %>%
  select(-result)
tests

format_p <- function(p) {
  if_else(p < .001, "< .001", str_remove(sprintf("%.3f", p), "^0"))
}
format_p(c(0.0321, 0.2, 0.00004))

table3 <- means %>%
  left_join(tests, by = "Measure") %>%
  mutate(
    Measure = case_when(
      Measure == "stress_fall" ~ "Stress, fall",
      Measure == "stress_spring" ~ "Stress, spring",
      Measure == "help_seeking" ~ "Help seeking"
    ),
    t  = sprintf("%.2f", t),
    df = sprintf("%.1f", df),
    p  = format_p(p)
  ) %>%
  select(Measure, `No program M (SD)` = No,
         `Program M (SD)` = Yes, t, df, p)

apa3 <- table3 %>%
  apa_table(
    number = 3,
    title  = "Stress and Help Seeking by Program Membership",
    note   = "Welch's *t* tests. A negative *t* means the program group scored higher. Stress was rated from 1 (*low*) to 10 (*high*), and help seeking from 1 (*never*) to 5 (*always*)."
  ) %>%
  compose(i = 3, j = 2, part = "header",
          value = as_paragraph("No program ", as_i("M"), " (", as_i("SD"), ")")) %>%
  compose(i = 3, j = 3, part = "header",
          value = as_paragraph("Program ", as_i("M"), " (", as_i("SD"), ")"))
apa3

# Write about it, don't repeat it ---------------------------------------

# Shortcuts, once you know the rules ------------------------------------

# Your turn -------------------------------------------------------------

# Remove the # signs, fill in each ___, and run it. Solutions are on the website.

# 1. Numbers for a descriptives table: Make desc with one row per grade and three columns of statistics for gpa: n, M and SD. Leave out missing GPAs.
# library(tidyverse)
# survey <- read_csv("data/clean_survey.csv")
#
# desc <- survey %>%
#   ___(gpa) %>%
#   summarise(n = ___, M = ___, SD = ___, .by = grade) %>%
#   arrange(grade)
# desc

# 2. Two decimals, always: Turn M and SD into text with exactly two decimals.
# library(tidyverse)
# d <- tibble(Grade = c(6, 7), M = c(3.1, 3.0349), SD = c(0.5, 0.5712))
#
# d <- d %>%
#   mutate(across(c(M, SD), \(x) ___))
# d

# 3. Format p values: Make p_apa: "< .001" for tiny values, and otherwise three decimals with no leading zero.
# library(tidyverse)
# p <- c(0.0452, 0.00002, 0.3)
#
# p_apa <- if_else(p < ___, ___, str_remove(sprintf("%.3f", p), ___))
# p_apa
