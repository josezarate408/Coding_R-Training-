# Chapter 1: Getting started
# Open R-Training.Rproj first, so the paths to the data folder work.
# Run one line at a time with Ctrl + Enter (Mac: Cmd + Return).

# R and RStudio ---------------------------------------------------------

# Running your first code -----------------------------------------------

2 + 3

# What it does:
#   + adds. R works out the line and prints the answer underneath.

# Comments --------------------------------------------------------------

# minutes in a school week of sleep, at 8 hours a night
8 * 60 * 5

# What it does:
#   * multiplies: 8 hours × 60 minutes × 5 nights. The line starting with # is
#   only a note, so R skips it.

# Storing things in objects ---------------------------------------------

sleep <- 7.5
sleep
sleep * 60

# What it does:
#   What each line does:
#   - sleep <- 7.5 stores 7.5 under the name sleep. Nothing prints, because
#     storing isn't asking to see it.
#   - sleep on its own prints what is stored.
#   - sleep * 60 uses the stored value. It does not change it.

sleep <- sleep + 1
sleep

# What it does:
#   R does the right side first (7.5 + 1), then stores the answer back in
#   sleep. The old value is replaced.

# Naming rules ----------------------------------------------------------

# This one stops with an error on purpose. Remove the # to try it.
# Sleep

# Using functions -------------------------------------------------------

round(7.4567, digits = 2)
sqrt(81)

# What it does:
#   - round(7.4567, digits = 2): take this number and keep 2 digits after the
#     decimal point.
#   - sqrt(81): the square root of 81.

# How to read a line of code --------------------------------------------

# Three questions for any line ------------------------------------------

nightly <- round(mean(c(7, 6.5, 8.2)), digits = 1)
nightly

# What it does:
#   1. Stored? Yes. nightly <- says the result will be called nightly.
#   2. Actions? Three. From the inside: c() combines the numbers, mean()
#     averages them, round() rounds the average.
#   3. Working on what? c() gets three numbers. mean() gets what c() made.
#     round() gets the average, plus the setting digits = 1.
#   In plain English: "nightly gets the average of 7, 6.5 and 8.2, rounded to
#   1 digit."

# Packages: extra functions ---------------------------------------------

# install.packages("tidyverse")   # once per computer
# library(tidyverse)              # every time you open R

# What it does:
#   - install.packages() downloads the package. The name needs quotes.
#   - library() switches it on for this session. No quotes needed.

# The packages in this training -----------------------------------------

# install.packages(c("tidyverse", "readxl", "janitor",
#                    "skimr", "flextable"))

# What it does:
#   c() holds several names together, so one command installs all five.

# When it goes wrong ----------------------------------------------------

# This one stops with an error on purpose. Remove the # to try it.
# slep * 60

# This one stops with an error on purpose. Remove the # to try it.
# "7.5" * 60

# This one stops with an error on purpose. Remove the # to try it.
# raed.csv("survey.csv")

# What it does:
#   Translated:
#   - object 'slep' not found: no object has that name. Check the spelling.
#   - non-numeric argument to binary operator: you tried math on text. The
#     quotation marks around "7.5" make it text.
#   - could not find function "raed.csv": a typo in a function name, or a
#     package you haven't loaded.

# Your turn -------------------------------------------------------------

# Remove the # signs, fill in each ___, and run it. Solutions are on the website.

# 1. Store and use: Store 6.5 in an object called screen_time. Then store the same time in minutes in screen_minutes.
# screen_time <- ___
# screen_minutes <- screen_time * ___
# screen_minutes

# 2. Fix three bugs: This code has three mistakes. Find and fix them so that avg holds the average, rounded to 1 digit.
# Total <- 15.5
# nights <- "2"
# avg <- rond(total / nights, digits = 1)
# avg
