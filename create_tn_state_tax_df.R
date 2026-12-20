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
    skip = skip_lines,
    # n_max = 55,
    col_types = "text"
  ) %>%
    select(where(~ !all(is.na(.)))) %>%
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
older_sheets <- "P05-"

input_071998_062000 <- file_dates %>%
  filter(date >= "1998-07-01" & date <= "2000-06-01") %>%
  filter(!date == "1998-11-01") %>% #### No data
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
    skip_lines = 3,
    file = file.path("Data", file)
  ) %>%
  select(!c(starts_with("sheet_suffix"), older_sheets))

################################# July 2000 through September 2002
older_sheets <- "P03-"

input_072000_092002 <- file_dates %>%
  filter(date >= "2000-07-01" & date <= "2002-09-01") %>%
  # filter(date >= "1998-07-01" & date <= "2002-09-01")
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
    skip_lines = 3,
    file = file.path("Data", file)
  ) %>%
  select(!c(starts_with("sheet_suffix"), older_sheets)) %>%
  mutate(
    sheet = case_when(
      date == as.Date("2002-01-01") & sheet == "P03-0102" ~ "p03-0102",
      #      date <= as.Date("2000-06-01")  ~ sub(sheet, "P03", "P05"),
      #
      TRUE ~ sheet
    )
  )

################################# October 2002 through September 2013
older_sheets <- "P03-"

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
    skip_lines = 3,
    file = file.path("Data", file)
  ) %>%
  select(!c(starts_with("sheet_suffix"), older_sheets)) %>%
  mutate(
    sheet = case_when(
      date == as.Date("2003-04-01") & sheet == "P03-0403" ~ "P03-0304",
      date == as.Date("2013-02-01") & sheet == "P03-0213" ~ "P03-0213)",

      TRUE ~ sheet
    )
  )

################################# October 2013 - December 2014
older_sheets <-
  c("P03-", "P04-", "P05-")

input_102013_122014 <- file_dates %>%
  filter(date >= "2013-10-01" & date <= "2014-12-01") %>%
  expand_grid(older_sheets) %>%
  # bind_rows(input_july14) %>%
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
    skip_lines = 3,
    file = file.path("Data", file)
  ) %>%
  select(!c(starts_with("sheet_suffix"), older_sheets)) %>%
  mutate(
    sheet = case_when(
      date == as.Date("2013-11-01") & sheet == "P03-1113" ~ "P3-1113",
      date == as.Date("2013-11-01") & sheet == "P04-1113" ~ "P4-1113",
      date == as.Date("2013-11-01") & sheet == "P05-1113" ~ "P5-1113",

      date == as.Date("2013-12-01") & sheet == "P03-1213" ~ "P3-1213",
      date == as.Date("2013-12-01") & sheet == "P04-1213" ~ "P4-1213",
      date == as.Date("2013-12-01") & sheet == "P05-1213" ~ "P5-1213",

      date == as.Date("2014-01-01") & sheet == "P03-0114" ~ "P3-0114",
      date == as.Date("2014-01-01") & sheet == "P04-0114" ~ "P4-0114",
      date == as.Date("2014-01-01") & sheet == "P05-0114" ~ "P5-0114",

      date == as.Date("2014-03-01") & sheet == "P03-0314" ~ "Pg3",
      date == as.Date("2014-03-01") & sheet == "P04-0314" ~ "Pg4",
      date == as.Date("2014-03-01") & sheet == "P05-0314" ~ "Pg5",

      date == as.Date("2014-07-01") & sheet == "P03-0714" ~ "P02-0714",
      date == as.Date("2014-07-01") & sheet == "P04-0714" ~ "P03-0714",
      date == as.Date("2014-07-01") & sheet == "P05-0714" ~ "P04-0714",

      date == as.Date("2014-09-01") & sheet == "P03-0914" ~ "P03-1014",
      date == as.Date("2014-09-01") & sheet == "P04-0914" ~ "P04-1014",
      date == as.Date("2014-09-01") & sheet == "P05-0914" ~ "P05-1014",

      date == as.Date("2014-11-01") & sheet == "P03-1114" ~ "P03-1014",
      date == as.Date("2014-11-01") & sheet == "P04-1114" ~ "P04-1014",
      date == as.Date("2014-11-01") & sheet == "P05-1114" ~ "P05-1014",

      date == as.Date("2014-12-01") & sheet == "P03-1214" ~ "P03-1014",
      date == as.Date("2014-12-01") & sheet == "P04-1214" ~ "P04-1014",
      date == as.Date("2014-12-01") & sheet == "P05-1214" ~ "P05-1014",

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
  mutate(skip_lines = 7) %>%
  mutate(file = file.path("Data", file)) %>%
  mutate(
    sheet = case_when(
      date == as.Date("2016-07-01") & sheet == "Pg1" ~ "P01",

      TRUE ~ sheet
    )
  )


test2 <- pmap(input_012015_022026, make_a_df) %>% bind_rows()

################################# March 2026 through Current (September 2026)
sheets_new <- "Collections Summary MTD"

newer <- file_dates %>%
  filter(date >= "2026-03-01") %>%
  expand_grid(sheets_new) %>%
  mutate(skip_lines = 7) %>%
  mutate(file = file.path("Data", file)) %>%
  rename(sheet = sheets_new)

#test <- pmap(newer, make_a_df) %>% bind_rows()
################################# Put input data frames together
input <- bind_rows(
  input_071998_062000,
  input_072000_092002,
  input_102002_092013,
  input_102013_122014,
  input_012015_022026,
  newer
)

state_tax_detail <- pmap(input, make_a_df)

### Import unified tax names
tax_names <- read_csv("unified_tax_names.csv")

### Cleanup
rm(list = ls(pattern = "^input|^dat|^file|^newer|sheets"))

tn_state_tax_detail <- state_tax_detail %>%
  bind_rows() %>%
  select(-c(gain_loss, percent_delta)) %>%
  filter(!(is.na(last_fy) & is.na(current_fy))) %>%
  filter(!is.na(tax)) %>%
  filter(!tax == "TOTAL") %>%
  filter(!tax == "CLASS OF TAX") %>%
  mutate(fiscal_year = as.integer(fiscal_year)) %>%
  mutate(across(last_fy:current_fy, as.numeric)) %>%
  inner_join(tax_names, by = "tax") %>%
  separate(
    unified_name,
    into = c("tax_grouping", "tax_detail", "description"),
    sep = "_",
    extra = "merge",
    fill = "right"
  ) %>%
  mutate(
    tax_grouping_2026 = ifelse(
      str_detect(tax_grouping, c("Franchise|Excise|F&E")),
      "F&E",
      tax_grouping
    )
  )

rollup <- tn_state_tax_detail %>%
  group_by(date, tax_grouping_2026) %>%
  summarise(total = sum(current_fy)) %>%
  mutate(total = format(total, scientific = FALSE)) %>%
  ungroup()


gt <- rollup %>%
  filter(tax_grouping_2026 == "GrandTotal") %>%
  mutate(total = as.numeric(total)) %>%
  filter(date >= "2020-01-01")

plot(
  gt$date,
  gt$total,
  type = "l",
  xlab = "Date",
  ylab = "Total Tax Revenue",
  main = "Total Tax Revenue Over Time"
)


unique(rollup$tax_grouping_2026)
