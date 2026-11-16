library(tidyverse)
library(readxl)

make_a_df <- function(x, sheet, skip_lines, measure) {
  date <- basename(x) |>
    str_extract("\\d{6}") |>
    ym()

  nms <- c("county", "current_month", "end_of_fiscal_year")

  df <- read_excel(path = x, sheet = sheet, skip = skip_lines) |>
    select(1:6)

  bind_rows(
    set_names(df[, 1:3], nms),
    set_names(df[, 4:6], nms)
  ) |>
    filter(complete.cases(pick(everything()))) |>
    mutate(
      date = date,
      fiscal_year = if_else(month(date) >= 7, year(date) + 1L, year(date)),
      tax = measure,
      county = toupper(county)
    )
}

dat <- list.files("Data")

eofy_files <- dat %>%
  str_subset("\\d{4}06\\.(xls|xlsx)$") %>%
  file.path("Data", .)

july_files <- dat %>%
  str_subset("\\d{4}07\\.(xls|xlsx)$") %>%
  file.path("Data", .)


file_dates <- tibble(
  file = dat,
  date = dat |>
    str_extract("\\d{6}") |>
    ym()
)


test <- file_dates %>%
  filter(date >= "2016-09-01" & date <= "2026-02-01") %>%
  expand_grid(df)


# For September 2016 through February 2026, except July releases ###########
sheet <- c("Pg9", "Pg10", "Pg11", "Pg12", "Pg13", "Pg14")
measure <- c(
  "income",
  "motor_vehicle",
  "realty_transfer_mortgage",
  "state_sales",
  "local_sales",
  "business"
)

df <- tibble(sheet = sheet, measure = measure)


# For january 2015 - aug 2016, except July #####
sheet <- c("Pg9", "Pg10", "Pg11", "Pg12", "Pg13", "Pg14")
measure <- c(
  "income",
  "inherit_gift_estate",
  "motor_vehicle",
  "realty_transfer_mortgage",
  "state_sales",
  "local_sales"
)

# For September 2014 through December 2014
sheet <- c(
  "P09-1014",
  "P10-1014",
  "P11-1014",
  "P12-1014",
  "P13-1014",
  "P14-1014"
)
measure <- c(
  "income",
  "inherit_gift_estate",
  "motor_vehicle",
  "realty_transfer_mortgage",
  "state_sales",
  "local_sales"
)

### For July 2000 through August 2014 ## July shift in 2014 - No July shift before 2014
#### January 2002 uses lower case p for page prefix

library(tibble)
library(stringr)
library(lubridate)

dat <- list.files("Data")
