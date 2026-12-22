# Chapter 8: Data visualization with ggplot2
# Open R-Training.Rproj first, so the paths to the data folder work.
# Run one line at a time with Ctrl + Enter (Mac: Cmd + Return).

library(tidyverse)

library(tidyverse)
survey <- read_csv("data/clean_survey.csv")

# The pattern -----------------------------------------------------------

ggplot(survey, aes(x = screen_hours, y = sleep_hours)) +
  geom_point()

# survey %>%
#   filter(grade == 8) %>%
#   ggplot(aes(x = screen_hours, y = sleep_hours)) +
#   geom_point()

# Aesthetic mappings ----------------------------------------------------

ggplot(survey, aes(x = screen_hours, y = sleep_hours,
                   color = in_program)) +
  geom_point(size = 2)

# Mapping or setting? ---------------------------------------------------

ggplot(survey, aes(x = screen_hours, y = sleep_hours)) +
  geom_point(aes(color = "steelblue"))

# Histograms: one number column -----------------------------------------

ggplot(survey, aes(x = sleep_hours)) +
  geom_histogram(binwidth = 0.5, fill = "steelblue",
                 color = "white")

ggplot(survey, aes(x = sleep_hours)) +
  geom_histogram(binwidth = 2, fill = "steelblue", color = "white")

# Boxplots: a number across groups --------------------------------------

ggplot(survey, aes(x = in_program, y = stress_spring,
                   fill = in_program)) +
  geom_boxplot(show.legend = FALSE)

ggplot(survey, aes(x = in_program, y = stress_spring)) +
  geom_boxplot(outlier.shape = NA, fill = "grey90") +
  geom_jitter(width = 0.2, height = 0.1, alpha = 0.4,
              color = "steelblue")

# Scatterplots: two number columns --------------------------------------

ggplot(survey, aes(x = screen_hours, y = sleep_hours)) +
  geom_jitter(alpha = 0.4, width = 0.1, height = 0.1) +
  geom_smooth(method = "lm", color = "darkorange")

# Bar charts: counting categories ---------------------------------------

ggplot(survey, aes(y = school)) +
  geom_bar(fill = "steelblue")

ggplot(survey, aes(y = fct_rev(fct_infreq(school)))) +
  geom_bar(fill = "steelblue") +
  labs(y = NULL)

# geom_bar() or geom_col()? ---------------------------------------------

survey %>%
  summarise(avg = mean(help_seeking, na.rm = TRUE),
            .by = in_program) %>%
  ggplot(aes(x = in_program, y = avg)) +
  geom_col(fill = "steelblue", width = 0.6)

# Two categories --------------------------------------------------------

ggplot(survey, aes(x = factor(grade), fill = in_program)) +
  geom_bar(position = "fill") +
  scale_y_continuous(labels = scales::percent)

# Faceting: small multiples ---------------------------------------------

ggplot(survey, aes(x = screen_hours, y = sleep_hours)) +
  geom_point(alpha = 0.4) +
  geom_smooth(method = "lm", color = "darkorange") +
  facet_wrap(~ grade, labeller = label_both)

survey %>%
  pivot_longer(c(stress_fall, stress_spring),
               names_to = "season", names_prefix = "stress_",
               values_to = "stress") %>%
  ggplot(aes(x = season, y = stress)) +
  geom_boxplot(fill = "steelblue", alpha = 0.5) +
  facet_wrap(~ in_program, labeller = label_both)

# Customizing graphs ----------------------------------------------------

p <- ggplot(survey, aes(x = screen_hours, y = sleep_hours,
                        color = in_program)) +
  geom_jitter(alpha = 0.5, width = 0.1, height = 0.1) +
  geom_smooth(method = "lm", se = FALSE) +
  scale_color_manual(values = c(No = "grey45",
                                Yes = "darkorange")) +
  labs(
    title   = "More screen time, less sleep",
    x       = "Screen time (hours per day)",
    y       = "Sleep (hours per night)",
    color   = "In program?",
    caption = "Practice data, not real students"
  ) +
  theme_minimal(base_size = 15) +
  theme(legend.position = "bottom")
p

# Exporting graphs ------------------------------------------------------

# ggsave("sleep_plot.png", plot = p,
#        width = 6.5, height = 4.5, dpi = 300)

# Which graph? ----------------------------------------------------------

# Your turn -------------------------------------------------------------

# Remove the # signs, fill in each ___, and run it. Solutions are on the website.

# 1. Draw a histogram: Make a histogram of gpa with a bin width of 0.25. Store it in p.
# library(tidyverse)
# survey <- read_csv("data/clean_survey.csv")
#
# p <- ggplot(survey, aes(x = ___)) +
#   ___(binwidth = ___, fill = "steelblue", color = "white")
# p

# 2. Boxplot by grade: Compare screen_hours across grades with a boxplot, one box per grade.
# library(tidyverse)
# survey <- read_csv("data/clean_survey.csv")
#
# p <- ggplot(survey, aes(x = ___, y = ___)) +
#   ___()
# p

# 3. Finish a graph: Make a scatterplot of sleep_hours (x) and stress_fall (y), with one panel per in_program and a title.
# library(tidyverse)
# survey <- read_csv("data/clean_survey.csv")
#
# p <- ggplot(survey, aes(x = sleep_hours, y = stress_fall)) +
#   geom_jitter(alpha = 0.5) +
#   ___(~ ___) +
#   labs(title = ___,
#        x = "Sleep (hours)", y = "Fall stress (1 to 10)")
# p
