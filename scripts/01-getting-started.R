# Chapter 1: Getting started
# Open R-Training.Rproj first, so the paths to the data folder work.
# Run one line at a time with Ctrl + Enter (Mac: Cmd + Return).

# R and RStudio ---------------------------------------------------------

# Running your first code -----------------------------------------------

2 + 3

# Comments --------------------------------------------------------------

# minutes in a school week of sleep, at 8 hours a night
8 * 60 * 5

# Storing things in objects ---------------------------------------------

sleep <- 7.5
sleep
sleep * 60

sleep <- sleep + 1
sleep

# Naming rules ----------------------------------------------------------

# This one stops with an error on purpose. Remove the # to try it.
# Sleep

# Using functions -------------------------------------------------------

round(7.4567, digits = 2)
sqrt(81)

# Packages: extra functions ---------------------------------------------

# install.packages("tidyverse")   # once per computer
# library(tidyverse)              # every time you open R

# The packages in this training -----------------------------------------

# install.packages(c("tidyverse", "readxl", "janitor",
#                    "skimr", "flextable"))

# When it goes wrong ----------------------------------------------------

# This one stops with an error on purpose. Remove the # to try it.
# slep * 60

# This one stops with an error on purpose. Remove the # to try it.
# "7.5" * 60

# This one stops with an error on purpose. Remove the # to try it.
# raed.csv("survey.csv")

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
