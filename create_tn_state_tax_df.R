library(tidyverse)
library(readxl)

make_a_df <- function(file, date, sheet, skip_lines) {
  nms <- c(
    "tax",
    "last_last_fy",
    "last_fy",
    "current_fy",
    "col5",
    "col6",
    "col7",
    "col8"
  )

  df <- read_excel(
    path = file,
    sheet = sheet,
    range = cell_limits(c(skip_lines + 1, NA), c(NA, NA)),
    col_types = "text"
  ) %>%
    select(1:8) %>%
    set_names(nms) %>%
    mutate(
      date = date,
      fiscal_year = if_else(month(date) >= 7, year(date) + 1L, year(date))
    )
}

dat <- list.files("Data")

file_dates <- tibble(
  file = dat,
  date = dat %>%
    str_extract("\\d{6}") %>%
    ym()
)

################################# July 1998 through June 2000
older_sheets <- "P01-"

input_071998_062000 <- file_dates %>%
  filter(date >= "1998-07-01" & date <= "2000-06-01") %>%
  #filter(!date == "1998-11-01") %>% #### No data
  expand_grid(older_sheets) %>%
  mutate(
    sheet_suffix_month = str_pad(
      string = month(date),
      width = 2,
      side = "left",
      pad = "0"
    ),
    sheet_suffix_year = substr(year(date), start = 3, stop = 4),
    sheet_suffix = paste0(sheet_suffix_month, sheet_suffix_year)
  ) %>%
  mutate(
    sheet = paste0(older_sheets, sheet_suffix),
    skip_lines = 4,
    file = file.path("Data", file)
  ) %>%
  select(!c(starts_with("sheet_suffix"), older_sheets))

################################# July 2000 through September 2002
older_sheets <- "P01-"

input_072000_092002 <- file_dates %>%
  filter(date >= "2000-07-01" & date <= "2002-09-01") %>%
  filter(!month(date) == 7) %>% ### remove July in this time span
  expand_grid(older_sheets) %>%
  mutate(
    sheet_suffix_month = str_pad(
      string = month(date),
      width = 2,
      side = "left",
      pad = "0"
    ),
    sheet_suffix_year = substr(year(date), start = 3, stop = 4),
    sheet_suffix = paste0(sheet_suffix_month, sheet_suffix_year)
  ) %>%
  mutate(
    sheet = paste0(older_sheets, sheet_suffix),
    skip_lines = 9,
    file = file.path("Data", file)
  ) %>%
  select(!c(starts_with("sheet_suffix"), older_sheets)) %>%
  mutate(
    sheet = case_when(
      date == as.Date("2002-01-01") & sheet == "P01-0102" ~ "p01-0102",

      TRUE ~ sheet
    )
  )

################################# October 2002 through September 2013
older_sheets <- "P01-"

input_102002_092013 <- file_dates %>%
  filter(date >= "2002-10-01" & date <= "2013-09-01") %>%
  expand_grid(older_sheets) %>%
  mutate(
    sheet_suffix_month = str_pad(
      string = month(date),
      width = 2,
      side = "left",
      pad = "0"
    ),
    sheet_suffix_year = substr(year(date), start = 3, stop = 4),
    sheet_suffix = paste0(sheet_suffix_month, sheet_suffix_year)
  ) %>%
  mutate(
    sheet = paste0(older_sheets, sheet_suffix),
    skip_lines = 9,
    file = file.path("Data", file)
  ) %>%
  select(!c(starts_with("sheet_suffix"), older_sheets)) %>%
  mutate(
    sheet = case_when(
      date == as.Date("2003-04-01") & sheet == "P01-0403" ~ "P01-0304",
      date == as.Date("2013-07-01") & sheet == "P01-0713" ~ "P1-0713",
      date == as.Date("2013-08-01") & sheet == "P01-0813" ~ "P1-0813 ",
      #### Requires a space at the end of the sheet name to match the actual sheet name in the Excel file

      TRUE ~ sheet
    )
  )

################################# October 2013 - December 2014
older_sheets <- "P01-"

input_102013_122014 <- file_dates %>%
  filter(date >= "2013-10-01" & date <= "2014-12-01") %>%
  expand_grid(older_sheets) %>%
  mutate(
    sheet_suffix_month = str_pad(
      string = month(date),
      width = 2,
      side = "left",
      pad = "0"
    ),
    sheet_suffix_year = substr(year(date), start = 3, stop = 4),
    sheet_suffix = paste0(sheet_suffix_month, sheet_suffix_year)
  ) %>%
  mutate(
    sheet = paste0(older_sheets, sheet_suffix),
    skip_lines = 9,
    file = file.path("Data", file)
  ) %>%
  select(!c(starts_with("sheet_suffix"), older_sheets)) %>%
  mutate(
    sheet = case_when(
      date == as.Date("2014-03-01") & sheet == "P01-0314" ~ "Pg1",

      date == as.Date("2014-09-01") & sheet == "P01-0914" ~ "P01-1014",

      date == as.Date("2014-11-01") & sheet == "P01-1114" ~ "P01-1014",

      date == as.Date("2014-12-01") & sheet == "P01-1214" ~ "P01-1014",

      TRUE ~ sheet
    )
  )

################################# January 2015 through February 2026
july_sheets <- "Pg1"

dat_july <- tibble(sheet = july_sheets)

input_july_2015_2025 <- file_dates %>%
  filter(date >= "2015-01-01" & date <= "2026-02-01" & month(date) == 7) %>%
  expand_grid(dat_july)

sheets <- "Pg1"

dat_sheets <- tibble(sheet = sheets)

input_012015_022026 <- file_dates %>%
  filter(date >= "2015-01-01" & date <= "2026-02-01") %>%
  filter(!month(date) == 7) %>% ### remove July in this time span
  expand_grid(dat_sheets) %>%
  bind_rows(input_july_2015_2025) %>% ### add July back into time span
  mutate(skip_lines = 9) %>%
  mutate(file = file.path("Data", file)) %>%
  mutate(
    sheet = case_when(
      date == as.Date("2016-07-01") & sheet == "Pg1" ~ "P01",

      TRUE ~ sheet
    )
  )

################################# March 2026 through Current (September 2026)
sheets_new <- "Collections Summary MTD"

newer <- file_dates %>%
  filter(date >= "2026-03-01") %>%
  expand_grid(sheets_new) %>%
  mutate(skip_lines = 7) %>%
  mutate(file = file.path("Data", file)) %>%
  rename(sheet = sheets_new)

################################# Put input data frames together
input <- bind_rows(
  input_071998_062000,
  input_072000_092002,
  input_102002_092013,
  input_102013_122014,
  input_012015_022026,
  newer
)

state_tax <- pmap(input, make_a_df)

### Cleanup
rm(list = ls(pattern = "^input|^dat|^file|^newer|sheets"))

tn_state_tax <- state_tax %>%
  bind_rows() %>%
  select(-starts_with("col")) %>%
  select(-starts_with("last_")) %>%
  filter(!(is.na(tax))) %>%
  filter(!str_starts(tax, "/RE")) %>%
  filter(!tax == "End of worksheet") %>%
  filter(!tax == "MACRO: Z") %>%
  filter(!tax == "CLASS OF TAX") %>%
  filter(!tax == "Local Government") %>%
  mutate(
    tax = case_when(
      str_detect(tax, "Inheritance") ~ "Inheritance, Gift & Estate",
      str_detect(tax, "TVA") ~ "TVA - In Lieu",
      str_detect(tax, "Mixed") ~ "Mixed Drink (LBD)",
      str_detect(tax, "Petroleum") ~ "Petroleum Special",
      tax == "Motor Vehicle Reg." ~ "Motor Vehicle Registration",
      tax == "TOTAL" ~ "TOTAL STATE COLLECTIONS",

      TRUE ~ tax
    )
  ) %>%
  mutate(
    fiscal_year = as.integer(fiscal_year),
    current_fy = as.numeric(current_fy)
  ) %>%
  mutate(
    tax = case_when(
      str_detect(tax, "Unauth") ~ "Unauthorized Substance Tax",
      TRUE ~ tax
    )
  ) %>%
  mutate(
    tax_grouping_2026 = ifelse(
      tax %in%
        c("Unauthorized Substance Tax", "Gross Receipts", "Coin Amusement"),
      "Miscellaneous Taxes",
      tax
    )
  ) %>%
  mutate(
    tax_grouping_2026 = ifelse(
      tax %in%
        c("Excise", "Franchise"),
      "Franchise & Excise",
      tax_grouping_2026
    )
  ) %>%
  arrange(date) %>%
  group_by(fiscal_year, tax) %>%
  mutate(fiscal_ytd = cumsum(current_fy)) %>%
  ungroup() %>%
  rename(current_month = current_fy) %>%
  pivot_longer(
    cols = c(current_month, fiscal_ytd),
    names_to = "measure",
    values_to = "value"
  )

write_csv(tn_state_tax, "Output/tn_state_tax.csv")
