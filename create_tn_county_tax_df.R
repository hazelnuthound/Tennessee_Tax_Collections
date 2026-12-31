library(tidyverse)
library(readxl)

make_a_df <- function(file, date, sheet, skip_lines) {
  nms <- c("county", "current_month", "fiscal_ytd")

  measure <- read_excel(
    path = file,
    sheet = sheet,
    skip = 1,
    n_max = 10,
    col_types = "text"
  ) %>%
    slice(1) %>%
    select(1:2) %>%
    summarise(value = paste(.[[1]], .[[2]], sep = " ")) %>%
    pull(value)

  df <- read_excel(
    path = file,
    sheet = sheet,
    skip = skip_lines,
    n_max = 55,
    col_types = "text"
  ) %>%
    select(1:6)

  bind_rows(
    set_names(df[, 1:3], nms),
    set_names(df[, 4:6], nms)
  ) %>%
    filter(complete.cases(pick(everything()))) %>%
    mutate(
      date = date,
      fiscal_year = if_else(month(date) >= 7, year(date) + 1L, year(date)),
      tax = measure,
      county = toupper(county)
    )
}

dat <- list.files("Data")

file_dates <- tibble(
  file = dat,
  date = dat %>%
    str_extract("\\d{6}") %>%
    ym()
)

######################## July 1998 through June 2000
older_sheets <- c(
  "P11-",
  "P12-",
  "P13-",
  "P14-",
  "P15-",
  "P16-"
)

input_071998_062000 <- file_dates %>%
  filter(date <= "2000-06-01") %>%
  expand_grid(older_sheets) %>%
  mutate(
    sheet_suffix_month = str_pad(
      month(date),
      width = 2,
      side = "left",
      pad = "0"
    ),
    sheet_suffix_year = substr(year(date), 3, 4),
    sheet_suffix = paste0(sheet_suffix_month, sheet_suffix_year)
  ) %>%
  mutate(
    sheet = paste0(older_sheets, sheet_suffix),
    skip_lines = 3,
    file = file.path("Data", file)
  ) %>%
  select(!c(starts_with("sheet_suffix"), older_sheets))

######################## July 2000 through January 2002
older_sheets <- c(
  "P09-",
  "P10-",
  "P11-",
  "P12-",
  "P13-",
  "P14-"
)

input_072000_012002 <- file_dates %>%
  filter(date >= "2000-07-01" & date <= "2002-01-01") %>%
  expand_grid(older_sheets) %>%
  mutate(
    sheet_suffix_month = str_pad(
      month(date),
      width = 2,
      side = "left",
      pad = "0"
    ),
    sheet_suffix_year = substr(year(date), 3, 4),
    sheet_suffix = paste0(sheet_suffix_month, sheet_suffix_year)
  ) %>%
  mutate(
    sheet = paste0(older_sheets, sheet_suffix),
    skip_lines = 3,
    file = file.path("Data", file)
  ) %>%
  select(!c(starts_with("sheet_suffix"), older_sheets)) %>%
  filter(!(date == "2001-04-01" & sheet == "P14-0401")) %>%
  mutate(
    sheet = if_else(
      date == as.Date("2002-01-01"),
      str_replace(sheet, "P", "p"),
      sheet
    )
  )

######################## February 2002 through August 2014
sheets_july14 <- c(
  "P05-",
  "P06-",
  "P07-",
  "P08-",
  "P09-",
  "P10-"
)

input_july14 <- file_dates %>%
  filter(date == "2014-07-01") %>%
  expand_grid(sheets_july14) %>%
  rename(older_sheets = sheets_july14)

older_sheets <- c(
  "P09-",
  "P10-",
  "P11-",
  "P12-",
  "P13-",
  "P14-"
)

input_022002_082014 <- file_dates %>%
  filter(date >= "2002-02-01" & date <= "2014-08-01") %>%
  filter(!date == "2014-07-01") %>% ### remove July 2014
  expand_grid(older_sheets) %>%
  bind_rows(input_july14) %>%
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
  filter(!(date == "2007-08-01" & sheet == "P11-0807")) %>% ### missing sheet
  filter(!(date == "2008-11-01" & sheet == "P11-1108")) %>% ### missing sheet
  mutate(
    sheet = if_else(
      date == as.Date("2003-04-01"),
      str_replace(sheet, "0403", "0304"),
      sheet
    ),
    sheet = case_when(
      date == as.Date("2003-10-01") & sheet == "P10-1003" ~ "P10-0202",
      date == as.Date("2004-03-01") & sheet == "P11-0304" ~ "P11-0302",
      date == as.Date("2004-09-01") & sheet == "P10-0904" ~ "P10-0202",
      date == as.Date("2005-07-01") & sheet == "P12-0705" ~ "P12-0202",
      date == as.Date("2006-07-01") & sheet == "P10-0706" ~ "P10-0076",
      date == as.Date("2006-09-01") & sheet == "P12-0906" ~ "P12-0202",

      date == as.Date("2006-10-01") & sheet == "P09-1006" ~ "P09-0202",
      date == as.Date("2006-10-01") & sheet == "P10-1006" ~ "P10-0605",
      date == as.Date("2006-10-01") & sheet == "P11-1006" ~ "P11-0302",
      date == as.Date("2006-10-01") & sheet == "P12-1006" ~ "P12-0202",
      date == as.Date("2006-10-01") & sheet == "P13-1006" ~ "P13-0605",
      date == as.Date("2006-10-01") & sheet == "P14-1006" ~ "P14-0202",

      date == as.Date("2007-03-01") & sheet == "P13-0307" ~ "P13-00307",
      date == as.Date("2007-04-01") & sheet == "P14-0407" ~ "P14-0202",
      date == as.Date("2007-08-01") & sheet == "P10-0807" ~ "P10-00807",

      date == as.Date("2009-03-01") & sheet == "P12-0309" ~ "P12-0202",
      date == as.Date("2009-05-01") & sheet == "P11-0509" ~ "P11-0302",

      date == as.Date("2010-04-01") & sheet == "P11-0410" ~ "P11-0302",
      date == as.Date("2010-04-01") & sheet == "P13-0410" ~ "P13-0605",

      date == as.Date("2011-02-01") & sheet == "P11-0211" ~ "P11-0302",
      date == as.Date("2011-02-01") & sheet == "P13-0211" ~ "P13-0605",
      date == as.Date("2011-09-01") & sheet == "P12-0911" ~ "P12-0202",

      date == as.Date("2012-01-01") & sheet == "P11-0112" ~ "P11-0302",
      date == as.Date("2012-03-01") & sheet == "P11-0312" ~ "P11-0302",
      date == as.Date("2012-04-01") & sheet == "P11-0412" ~ "P11-0302",
      date == as.Date("2012-06-01") & sheet == "P09-0612" ~ "P09-0212",

      date == as.Date("2013-02-01") & sheet == "P11-0213" ~ "P11-01213",
      date == as.Date("2013-05-01") & sheet == "P13-0513" ~ "P13-0605",

      date == as.Date("2014-03-01") & sheet == "P09-0314" ~ "Pg9",
      date == as.Date("2014-03-01") & sheet == "P10-0314" ~ "Pg10",
      date == as.Date("2014-03-01") & sheet == "P11-0314" ~ "Pg11",
      date == as.Date("2014-03-01") & sheet == "P12-0314" ~ "Pg12",
      date == as.Date("2014-03-01") & sheet == "P13-0314" ~ "Pg13",
      date == as.Date("2014-03-01") & sheet == "P14-0314" ~ "Pg14",

      TRUE ~ sheet
    )
  )

######################## For September 2014 through December 2014
odd_2014_sheets <- c(
  "P09-1014",
  "P10-1014",
  "P11-1014",
  "P12-1014",
  "P13-1014",
  "P14-1014"
)

odd_2014_sheets <- tibble(sheet = odd_2014_sheets)

input_092014_122014 <- file_dates %>%
  filter(date >= "2014-09-01" & date <= "2014-12-01") %>%
  expand_grid(odd_2014_sheets) %>%
  mutate(skip_lines = 3) %>%
  mutate(file = file.path("Data", file))

######################## January 2015 through February 2026
sheets_july <- c(
  "Pg5",
  "Pg6",
  "Pg7",
  "Pg8",
  "Pg9",
  "Pg10"
)

sheets_july <- tibble(sheet = sheets_july)

input_012015_022026_july <- file_dates %>%
  filter(date >= "2015-01-01" & date <= "2026-02-01") %>%
  filter(month(date) == 7) %>% ### July
  expand_grid(sheets_july)

sheets <- c(
  "Pg9",
  "Pg10",
  "Pg11",
  "Pg12",
  "Pg13",
  "Pg14"
)

dat_sheets <- tibble(sheet = sheets)

input_012015_022026 <- file_dates %>%
  filter(date >= "2015-01-01" & date <= "2026-02-01") %>%
  filter(!month(date) == 7) %>% ### remove July in this time span
  expand_grid(dat_sheets) %>%
  bind_rows(input_012015_022026_july) %>%
  mutate(skip_lines = 3) %>%
  mutate(file = file.path("Data", file)) %>%
  mutate(
    sheet = if_else(
      file == "Data/Main202009.xlsx" & sheet == "Pg14",
      "Pg 14",
      sheet
    )
  ) %>%
  mutate(
    sheet = if_else(
      file == "Data/Main202407.xlsx" & sheet == "Pg5",
      "Pg 5",
      sheet
    )
  )

################### January 2015 - February 2026 --- input_012015_022026
################### For September 2014 through December 2014 --- input_092014_122014
################### February 2002 - August 2014 --- input_022002_082014
################### July 2000 - January 2002 --- input_072000_012002
################### July 1998 - June 2000 --- input_071998_062006
################### March 2026 - Current (September 2026) --- newer

input <- bind_rows(
  input_012015_022026,
  input_092014_122014,
  input_022002_082014,
  input_072000_012002,
  input_071998_062000
)

older_dat <- pmap(input, make_a_df)


######################## March 2026 through Current (September 2026)

sheets_new <- c(
  "Mixed Drink by County",
  "Motor Vehicle by County",
  "Realty by County",
  "State Sales by County",
  "Local Sales by County",
  "Business Tax by County"
)

newer <- file_dates %>%
  filter(date >= "2026-03-01") %>%
  expand_grid(sheets_new) %>%
  mutate(skip = 4) %>%
  mutate(file = file.path("Data", file)) %>%
  rename(sheet = sheets_new)

newer_dat <- pmap(
  newer,
  \(file, date, sheet, skip_lines) {
    nms <- c("county", "current_month", "fiscal_ytd")

    df <- read_excel(
      path = file,
      sheet = sheet,
      skip = skip_lines,
      col_types = "text"
    ) %>%
      select(1:3) %>%
      set_names(nms) %>%
      mutate(
        date = date,
        fiscal_year = if_else(
          month(date) >= 7,
          year(date) + 1L,
          year(date)
        ),
        tax = sheet,
        county = toupper(county)
      )

    df
  }
) %>%
  bind_rows()


county_tax_dat <- bind_rows(older_dat, newer_dat) %>%
  mutate(across(current_month:fiscal_ytd, as.numeric)) %>%
  mutate(
    tax_better = case_when(
      str_detect(str_to_lower(tax), "income") ~ "income",
      str_detect(str_to_lower(tax), "inheritance|gift|estate") ~ "inheritance",
      str_detect(str_to_lower(tax), "business") ~ "business",
      str_detect(str_to_lower(tax), "state sales") ~ "state_sales",
      str_detect(str_to_lower(tax), "local sales") ~ "local_sales",
      str_detect(str_to_lower(tax), "realty") ~ "realty",
      str_detect(str_to_lower(tax), "motor vehicle") ~ "motor_vehicle",
      str_detect(str_to_lower(tax), "mixed drink") ~ "mixed_drink",
      TRUE ~ NA_character_
    )
  ) %>%
  mutate(
    county = str_remove(county, "^\\d+\\.?\\s*"),
    county = recode(
      county,
      "-" = "LAUDERDALE",
      "JANATUR" = "DECATUR",
      "FEBATUR" = "DECATUR"
    )
  ) %>%
  filter(
    county != "",
    !county %in%
      c(
        "0",
        "11603",
        "10103",
        "3422.5799999999999",
        "5799999999999"
      )
  ) %>%
  mutate(fiscal_year = as.integer(fiscal_year)) %>%
  select(-tax) %>%
  rename(tax = tax_better) %>%
  pivot_longer(
    cols = c(current_month, fiscal_ytd),
    names_to = "measure",
    values_to = "value"
  )

### Cleanup
rm(list = ls(pattern = "^input|^dat|^file|^newer|sheets|older"))

write_csv(county_tax_dat, "Output/tn_county_tax.csv")
