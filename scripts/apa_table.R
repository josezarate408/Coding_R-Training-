# apa_table(): turn a finished tibble into an APA-style table for Word.
# Load it with:  source("scripts/apa_table.R")
library(tidyverse)
library(flextable)

apa_table <- function(data, number, title, note = NULL) {
  symbols <- c("n", "N", "M", "SD", "Mdn", "t", "df", "p", "r", "F", "d")

  ft <- flextable(data) %>%
    align(align = "center", part = "all") %>%
    align(j = 1, align = "left", part = "all") %>%
    italic(j = which(names(data) %in% symbols), part = "header") %>%
    # number and title: rows 1 and 2 of the header, on the left
    add_header_lines(values = title) %>%
    add_header_lines(values = str_c("Table ", number)) %>%
    align(i = 1:2, align = "left", part = "header") %>%
    italic(i = 1, italic = FALSE, part = "header") %>%
    italic(i = 2, part = "header") %>%
    bold(i = 1, part = "header") %>%
    # three lines: above the headings, below them, and at the bottom
    border_remove() %>%
    hline(i = 2, part = "header") %>%
    hline(i = 3, part = "header") %>%
    hline_bottom(part = "body")

  if (!is.null(note)) {
    # text between *stars* is written in italics
    pieces <- str_split_1(note, fixed("*"))
    pieces <- imap(pieces, \(x, i) if (i %% 2 == 0) as_i(x) else as_chunk(x))
    ft <- ft %>%
      add_footer_lines(
        values = as_paragraph(list_values = c(list(as_i("Note. ")), pieces))
      )
  }

  ft %>%
    font(fontname = "Times New Roman", part = "all") %>%
    fontsize(size = 12, part = "all") %>%
    set_table_properties(align = "left") %>%
    autofit()
}
