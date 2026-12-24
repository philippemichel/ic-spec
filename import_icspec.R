#  ------------------------------------------------------------------------
#
# Title : Import IC-SPEC
#    By : PhM
#  Date : 2026-07-30
#
#  ------------------------------------------------------------------------

importx <- function() {
  rm(list = ls())

  library(baseph)
  library(janitor)
  library(readODS)
  library(lubridate)
  library(tidyverse)
  library(labelled)

  nn <- c("", "NA", "nk", " ", "NK", "Nk", "Na", "nd","na")
  #
  pat <- read_ods("datas/patients.ods", sheet = 1, na = nn) |>
    clean_names() |>
    #  mutate(across(ends_with("dte"), dmy)) |>
    mutate(across(is.character, as.factor)) |>
    mutate(across(ends_with("dte"), dmy)) |>
    mutate(fevgclass = fct_relevel(
      fevgclass,
      "<40%", "[40-    50]%", ">50%"
    )) |>
    ## Recodage de pat$furosemiddose en pat$furosemiddose_rec
    mutate(furosemide = cut(furosemiddose,
      breaks = c(0, 100, 250, 1000),
      labels = c("< 100 mg", "100-250 mg", "> 250 mg")
    )) |>
    relocate(furosemide, .after = furosemiddose)
  bb <- read_ods("datas/patients.ods", sheet = 2, na = nn)
  var_label(pat) <- bb$nom
  #
  eval <- read_ods("datas/evala.ods", sheet = 1, na = nn) |>
    clean_names() |>
    #  mutate(across(ends_with("dte"), dmy)) |>
    mutate(across(is.character, as.factor)) |>
    mutate(across(ends_with("dte"), dmy)) |>
    mutate(securite = as.factor(ifelse(decisona == "Non" | decisonb == "Non",
      "Non", "Oui"
    ))) |>
    mutate(pertinence = as.factor(ifelse(pertinona == "Non" | pertinonb == "Non",
      "Non", "Oui"
    )))
  bb <- read_ods("datas/evala.ods", sheet = 2, na = nn)
  var_label(eval) <- bb$nom
  #


  save(pat, eval, file = "datas/icspec.RData")
}

importx()
load("datas/icspec.RData")
