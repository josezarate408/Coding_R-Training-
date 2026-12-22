# Graphs and code for the "Graph builder" in Chapter 8. Run from the repo root.
suppressPackageStartupMessages(library(tidyverse))
survey <- read_csv("data/clean_survey.csv", show_col_types = FALSE)
theme_set(theme_minimal(base_size = 15) + theme(plot.background = element_rect(fill = "white", colour = NA)))
aes_ <- c("x = sleep_hours", "x = factor(grade), y = stress_spring", "x = screen_hours, y = sleep_hours", "y = school")
geom <- c("geom_histogram(binwidth = 0.5)", "geom_boxplot()", "geom_jitter()", "geom_bar()")
out <- list()
for (g in 0:3) for (c in 0:1) for (f in 0:1) {
  col <- if (g == 2) "color" else "fill"
  code <- paste0("ggplot(survey, aes(", aes_[g + 1], if (c) paste0(",\n                   ", col, " = in_program"), ")) +\n  ", geom[g + 1], if (f) " +\n  facet_wrap(~ in_program)")
  k <- paste0(g, c, f); out[[k]] <- code; set.seed(1)
  suppressWarnings(ggsave(paste0("figures/lab-", k, ".png"), eval(parse(text = code)), width = 6.4, height = 4, dpi = 130))
}
jsonlite::write_json(out, "assets/graphs.json", auto_unbox = TRUE)
