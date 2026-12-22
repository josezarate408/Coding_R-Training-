# Makes the practice data. Everything here is invented: no real students or schools.
# Run from the repo root:  Rscript book/make_data.R
library(dplyr); library(stringr)
set.seed(408)
n <- 240
pick <- function(x, n, p = NULL) sample(x, n, replace = TRUE, prob = p)
clip <- function(x, a, b) pmin(pmax(x, a), b)

schools <- tibble::tibble(
  school = c("Lincoln Middle", "Mission Hills Middle", "Ocean View Middle", "Riverside Middle", "Sunset Middle", "Harbor Middle"),
  city = c("Salinas", "Salinas", "Monterey", "Watsonville", "Seaside", "Marina"),
  enrollment = c(820, 640, 510, 905, 700, 430), counselors = c(2, 2, 3, 1, 2, 1))

first <- c("Maria","Jose","Ana","Luis","Sofia","Diego","Emma","Liam","Noah","Olivia","Ava","Mateo","Camila","Angel","Jasmine","Malik","Aaliyah","Omar","Layla","Minh","Linh","Kai","Grace","Ethan","Carmen","Rafael","Bea","Paolo","Nina","Samir")
last <- c("Lopez","Garcia","Santos","Reyes","Nguyen","Tran","Johnson","Smith","Brown","Hassan","Ali","Martinez","Cruz","Ramirez","Lee","Walker","Flores","Torres","Davis","Kim")
nm <- expand.grid(l = last, f = first, stringsAsFactors = FALSE)
nm <- nm[sample(nrow(nm), n), ]

program <- pick(c("Yes", "No"), n, c(.45, .55))
grade <- pick(6:8, n)
screen <- round(clip(rnorm(n, 4 + (grade - 6) * .5, 1.5), .5, 11) * 2) / 2
sleep <- round(clip(rnorm(n, 8.9 - .28 * screen, .8), 4, 11) * 2) / 2
sf <- round(clip(rnorm(n, 6.2 - .7 * (sleep - 7.6), 1.4), 1, 10))
ss <- round(clip(sf + rnorm(n, ifelse(program == "Yes", -1.5, .1), 1.1), 1, 10))
clean <- tibble::tibble(
  student_id = sprintf("S%03d", 1:n),
  student_name = paste0(nm$l, ", ", nm$f),
  school = pick(c(schools$school[1:5], "Cedar Academy"), n, c(.23, .2, .17, .22, .15, .03)),
  grade = grade,
  gender = pick(c("Girl", "Boy", "Nonbinary"), n, c(.48, .47, .05)),
  home_language = pick(c("Spanish", "English", "Tagalog", "Vietnamese", "Arabic"), n, c(.42, .34, .1, .08, .06)),
  survey_date = as.Date("2026-03-02") + pick(c(0:4, 7:11, 14:18), n),
  sleep_hours = sleep, screen_hours = screen, stress_fall = sf, stress_spring = ss,
  help_seeking = clip(round(rnorm(n, ifelse(program == "Yes", 3.6, 2.9), 1)), 1, 5),
  gpa = round(clip(rnorm(n, 3.05 + .12 * (sleep - 7.6) - .04 * (sf - 6), .5), .8, 4), 2),
  in_program = program)
# real missing answers
for (v in c("sleep_hours", "screen_hours", "stress_spring", "help_seeking", "gpa", "home_language", "gender"))
  clean[[v]][sample(n, c(9, 8, 14, 7, 6, 5, 4)[match(v, c("sleep_hours", "screen_hours", "stress_spring", "help_seeking", "gpa", "home_language", "gender"))])] <- NA

# impossible values: we can't know the truth, so the clean file has NA there
ok <- which(complete.cases(clean)); bad <- sample(ok, 9)
clean$sleep_hours[bad[1:3]] <- NA; clean$stress_fall[bad[4:5]] <- NA
clean$gpa[bad[6:7]] <- NA; clean$screen_hours[bad[8:9]] <- NA

# ---- now make a mess ----
m <- clean |> mutate(across(everything(), as.character))
m$sleep_hours[bad[1:3]] <- c("75", "80", "65"); m$stress_fall[bad[4:5]] <- c("55", "77")
m$gpa[bad[6:7]] <- c("32", "28"); m$screen_hours[bad[8:9]] <- c("40", "35")
swap <- function(x, map) { for (k in names(map)) { i <- which(x == k); x[i] <- pick(map[[k]], length(i), c(rep(3 * (length(map[[k]]) - 1), 1), rep(1, length(map[[k]]) - 1))) }; x }
# (the first spelling in each list is the correct one and the most common)
m$school <- swap(m$school, list(
  "Lincoln Middle" = c("Lincoln Middle", "lincoln middle", "LINCOLN MIDDLE", "Lincoln  Middle", "Lincoln MS"),
  "Mission Hills Middle" = c("Mission Hills Middle", "mission hills middle", "Mission Hills MS"),
  "Ocean View Middle" = c("Ocean View Middle", "Oceanview Middle", "ocean view middle"),
  "Riverside Middle" = c("Riverside Middle", "RIVERSIDE MIDDLE", "Riverside MS", " Riverside Middle "),
  "Sunset Middle" = c("Sunset Middle", "sunset middle", "Sunset  Middle")))
m$grade <- swap(m$grade, list("6" = c("6", "6th", "Grade 6"), "7" = c("7", "7th", "seven"), "8" = c("8", "8th", "Grade 8")))
m$gender <- swap(m$gender, list(Girl = c("Girl", "girl", "F", "Female"), Boy = c("Boy", "boy", "M", "male"), Nonbinary = c("Nonbinary", "non-binary", "NB")))
m$home_language <- swap(m$home_language, list(Spanish = c("Spanish", "spanish", "SPANISH", "Spansh"), English = c("English", "english", "Eng"), Tagalog = c("Tagalog", "tagalog"), Vietnamese = c("Vietnamese", "vietnamese")))
m$in_program <- swap(m$in_program, list(Yes = c("Yes", "yes", "Y", "YES"), No = c("No", "no", "N", "NO")))
i <- sample(n, 30); m$student_name[i] <- toupper(m$student_name[i]); i <- sample(n, 30); m$student_name[i] <- tolower(m$student_name[i])
i <- sample(n, 14); m$student_id[i] <- tolower(m$student_id[i])
i <- sample(setdiff(which(!is.na(m$sleep_hours)), bad), 26); m$sleep_hours[i] <- paste(m$sleep_hours[i], pick(c("hrs", "hours"), 26))
d <- clean$survey_date; fmt <- pick(1:3, n, c(.6, .28, .12))
m$survey_date <- case_when(fmt == 1 ~ format(d, "%Y-%m-%d"), fmt == 2 ~ format(d, "%m/%d/%Y"), TRUE ~ format(d, "%B %d, %Y"))
for (v in c("sleep_hours", "screen_hours", "stress_spring", "help_seeking", "gpa")) { k <- which(is.na(m[[v]])); m[[v]][k] <- pick(c("", "-99", "N/A"), length(k), c(.35, .4, .25)) }
for (v in c("home_language", "gender")) { k <- which(is.na(m[[v]])); m[[v]][k] <- pick(c("", "N/A", "unknown"), length(k)) }

# duplicates: 6 exact copies, 3 students who submitted twice (an earlier version, to be dropped)
dup <- m[sample(n, 6), ]
j <- sample(setdiff(ok, c(bad, which(clean$survey_date < as.Date("2026-03-09")))), 3)
early <- m[j, ]; early$survey_date <- format(clean$survey_date[j] - 7, "%Y-%m-%d"); early$stress_spring <- as.character(clip(clean$stress_spring[j] + 2, 1, 10)); early$help_seeking <- "3"
test <- m[1:2, ]; test$student_id <- c("TEST1", "TEST2"); test$student_name <- c("Test, Test", "asdf"); test$sleep_hours <- c("0", "99"); test$survey_date <- "2026-02-27"
blank <- m[1, ]; blank[] <- ""
messy <- bind_rows(m, dup, early, test, blank); messy <- messy[sample(nrow(messy)), ]
names(messy) <- c("Student ID", "Student Name", "School", "GRADE", "gender", "Home Language", "Survey Date", "Sleep (hrs)", "screen time", "Stress Fall", "Stress Spring", "helpSeeking", "GPA", "In Program?")

# visits to the counselor, for joins, dates and strings
nv <- 150
w <- ifelse(is.na(clean$stress_fall), 5, clean$stress_fall)
visits <- tibble::tibble(
  student_id = sample(clean$student_id, nv, TRUE, w^2),
  visit_date = as.Date("2025-09-08") + sample(0:170, nv, TRUE),
  minutes = pick(c(15, 20, 30, 45), nv, c(.25, .3, .3, .15)),
  topic = pick(c("Stress - exams", "Stress - family", "Friends - conflict", "Friends - new school", "Sleep - screens", "Sleep - worry"), nv),
  referral = pick(c("teacher: Ms. Ortiz", "teacher: Mr. Chen", "self", "parent: phone call", "friend: brought by a friend"), nv, c(.2, .15, .35, .2, .1)))
visits$student_id[sample(nv, 4)] <- c("S901", "S902", "S903", "S904")
wk <- as.POSIXlt(visits$visit_date)$wday
visits$visit_date <- visits$visit_date + ifelse(wk == 0, 1, ifelse(wk == 6, 2, 0))
visits <- visits |> arrange(visit_date) |> mutate(visit_id = row_number(), .before = 1) |> mutate(visit_date = format(visit_date, "%m/%d/%Y"))

w <- function(x, f) write.csv(x, file.path("data", f), row.names = FALSE, na = "")
w(messy, "messy_survey.csv"); w(clean, "clean_survey.csv"); w(schools, "schools.csv"); w(visits, "counselor_visits.csv")
cat(nrow(messy), "messy rows,", nrow(clean), "clean rows\n")
