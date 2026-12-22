# Chapter 8: Data visualization with ggplot2
# Open R-Training.Rproj first, so the paths to the data folder work.
# Run one line at a time with Ctrl + Enter (Mac: Cmd + Return).

library(tidyverse)

library(tidyverse)
survey <- read_csv("data/clean_survey.csv")

# What it does:
#   Load the tidyverse, which includes ggplot2, and read the clean data.

# The pattern -----------------------------------------------------------

ggplot(survey, aes(x = screen_hours, y = sleep_hours)) +
  geom_point()

# What it does:
#   - ggplot(survey, ...): use this table.
#   - aes(x = ..., y = ...): screen time goes across, and sleep goes up.
#   - + geom_point(): draw a point for each student.

# survey %>%
#   filter(grade == 8) %>%
#   ggplot(aes(x = screen_hours, y = sleep_hours)) +
#   geom_point()

# What it does:
#   The pipe hands the filtered table to ggplot(), so you don't write the
#   data's name inside it.

# Aesthetic mappings ----------------------------------------------------

ggplot(survey, aes(x = screen_hours, y = sleep_hours,
                   color = in_program)) +
  geom_point(size = 2)

# What it does:
#   - color = in_program is inside aes(), so the color depends on that column.
#   - size = 2 is outside, so every point is the same size.

# Mapping or setting? ---------------------------------------------------

ggplot(survey, aes(x = screen_hours, y = sleep_hours)) +
  geom_point(aes(color = "steelblue"))

# What it does:
#   Inside aes(), R looks for something in the data that varies. It treats the
#   word "steelblue" as a category with one value and gives it the first
#   default color.

# Histograms: one number column -----------------------------------------

ggplot(survey, aes(x = sleep_hours)) +
  geom_histogram(binwidth = 0.5, fill = "steelblue",
                 color = "white")

# What it does:
#   What each part does:
#   - Only x is mapped. ggplot2 counts the y for you.
#   - binwidth = 0.5 makes each bar cover half an hour. Always set it
#     yourself. The default of 30 bins is rarely right.
#   - fill is the inside of the bars, and color is their outline.

ggplot(survey, aes(x = sleep_hours)) +
  geom_histogram(binwidth = 2, fill = "steelblue", color = "white")

# What it does:
#   Only one number changed: binwidth = 2 makes each bar cover two hours.

# Boxplots: a number across groups --------------------------------------

ggplot(survey, aes(x = in_program, y = stress_spring,
                   fill = in_program)) +
  geom_boxplot(show.legend = FALSE)

# What it does:
#   - x is the group, y is the number, and fill colors the inside of the
#     boxes.
#   - show.legend = FALSE hides the legend, because the x axis already says
#     which is which.

ggplot(survey, aes(x = in_program, y = stress_spring)) +
  geom_boxplot(outlier.shape = NA, fill = "grey90") +
  geom_jitter(width = 0.2, height = 0.1, alpha = 0.4,
              color = "steelblue")

# What it does:
#   - geom_boxplot() comes first, so it's drawn underneath.
#   - geom_jitter() adds the students on top. width and height set how far a
#     point can move.
#   - alpha = 0.4 makes the points see-through.

# Scatterplots: two number columns --------------------------------------

ggplot(survey, aes(x = screen_hours, y = sleep_hours)) +
  geom_jitter(alpha = 0.4, width = 0.1, height = 0.1) +
  geom_smooth(method = "lm", color = "darkorange")

# What it does:
#   What's new:
#   - alpha = 0.4 makes points see-through, so crowded spots look darker.
#   - geom_smooth(method = "lm") adds a straight line. The grey band shows how
#     uncertain the line is.
#   - Without method = "lm" you get a wiggly line that follows the data more
#     closely.

# Bar charts: counting categories ---------------------------------------

ggplot(survey, aes(y = school)) +
  geom_bar(fill = "steelblue")

# What it does:
#   Only y is mapped. geom_bar() counts the students at each school and uses
#   that as the bar's length.

ggplot(survey, aes(y = fct_rev(fct_infreq(school)))) +
  geom_bar(fill = "steelblue") +
  labs(y = NULL)

# What it does:
#   - Read fct_rev(fct_infreq(school)) from the inside: put the schools in
#     order of size, then flip it.
#   - labs(y = NULL) removes the axis title. The school names speak for
#     themselves.

# geom_bar() or geom_col()? ---------------------------------------------

survey %>%
  summarise(avg = mean(help_seeking, na.rm = TRUE),
            .by = in_program) %>%
  ggplot(aes(x = in_program, y = avg)) +
  geom_col(fill = "steelblue", width = 0.6)

# What it does:
#   - summarise() works out one average for each group.
#   - The pipe sends that two-row table to ggplot().
#   - geom_col() uses avg as the height, and width = 0.6 makes the bars
#     narrower.

# Two categories --------------------------------------------------------

ggplot(survey, aes(x = factor(grade), fill = in_program)) +
  geom_bar(position = "fill") +
  scale_y_continuous(labels = scales::percent)

# What it does:
#   - fill = in_program splits each bar into colors.
#   - position = "fill" makes every bar the same height.
#   - scales::percent writes 0.5 as 50%.

# Faceting: small multiples ---------------------------------------------

ggplot(survey, aes(x = screen_hours, y = sleep_hours)) +
  geom_point(alpha = 0.4) +
  geom_smooth(method = "lm", color = "darkorange") +
  facet_wrap(~ grade, labeller = label_both)

# What it does:
#   The first three lines are the scatterplot you already know. The last one
#   splits it by grade, and label_both writes "grade: 6" on top, not just "6."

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

# What it does:
#   - p <- stores the graph, and p at the end shows it.
#   - se = FALSE hides the grey band around each line.
#   - scale_color_manual(values = c(No = ..., Yes = ...)) gives each group its
#     color.
#   - Each line in labs() names one part of the graph.
#   - base_size = 15 makes all the text bigger.
#   - legend.position = "bottom" leaves more room for the graph.

# Exporting graphs ------------------------------------------------------

# ggsave("sleep_plot.png", plot = p,
#        width = 6.5, height = 4.5, dpi = 300)

# What it does:
#   The file name first, then which graph to save, then its size.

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
