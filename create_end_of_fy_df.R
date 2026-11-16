library(tidyverse)
library(readxl)

#### September 2016 to present have same sheet names
#### Business tax data starts in September 2016
#### 2017 first EOFY with business tax data

# Layout for September 2016 through February 2026, except July releases
# Tab Pg1 Summary
# Tab Pg2 FYTD Summary
# Tabs Pg3, Pg4, Pg5 current month detail
# Tabs Pg6, Pg7, Pg8 FYTD detail
# Tab Pg9 County - Income
# Tab Pg10 County - Motor Vehicle
# Tab Pg11 County - Realty Transfer and Mortgage
# Tab Pg12 County - State Sales
# Tab Pg13 County - Local Sales
# Tab Pg14 County - Business - State and Local
# Tabs Pg15, Pg16 Tax by Classification (type of establishment) current month detail
# Tabs Pg17, Pg18 Tax by Classification (type of establishment) FYTD detail

# July 2016 weird

#Layout starting January 2004 through December 2014
# P09-mmyy - Income
# P10-mmyy - Inheritance, gift & estate
# P11-mmyy - Motor vehicle
# P12-mmyy - Realty Transfer and Mortgage
# P13-mmyy - State Sales
# P14-mmyy - Local Sales

make_a_df <- function(x, pick_a_sheet, skippy, which_tax) {
  date <- substr(x, nchar(x) - 10, nchar(x) - 5)
  df <- read_excel(x, sheet = pick_a_sheet, skip = skippy)
  df <- df[, c(1:6)]
  df_1 <- df[, c(1:3)]
  df_2 <- df[, c(4:6)]
  df_names <- c("county", "current_month", "end_of_fiscal_year")
  names(df_1) <- df_names
  names(df_2) <- df_names
  df_1 <- rbind(df_1, df_2)
  df_1 <- df_1[complete.cases(df_1), ]
  df_1$raw_date <- rep_len(date, nrow(df_1))
  df_1$year <- as.numeric(substr(df_1$raw_date, 1, 4))
  df_1$month <- substr(df_1$raw_date, 5, 6)
  df_1$date <- as.Date(paste0(df_1$year, "-", df_1$month, "-01"))
  df_1$month_numeric <- as.numeric(df_1$month)
  df_1$fiscal_year <- ifelse(df_1$month_numeric >= 7, df_1$year + 1, df_1$year)
  df_1$tax <- rep_len(which_tax, nrow(df_1))
  df_1$county <- toupper(df_1$county)
  return(df_1)
}


######## FY 2017 through FY 2022
#### For September 2016 to present
#### 2017 first EOFY with business tax data
final_destination_path <- "~/Local_Data/TN_Dept_Rev/"
final_destination <- sort(list.files(final_destination_path))
k <- which(final_destination == "main201706.xlsx")
final_destination <- final_destination[-c(1:k - 1)]
### Select June to get EOFY data
final_destination <- final_destination[grepl("*.06.xlsx", final_destination)]
final_destination <- paste0(final_destination_path, final_destination)

#### Create dataframes for each tax
Income_Tax <- lapply(final_destination, make_a_df, "Pg9", 3, "income")
Motor_Vehicle_Tax <- lapply(
  final_destination,
  make_a_df,
  "Pg10",
  3,
  "motor_vehicle"
)
Realty_Transfer_Tax <- lapply(
  final_destination,
  make_a_df,
  "Pg11",
  3,
  "realty_transfer_mortgage"
)
State_Sales_Tax <- lapply(
  final_destination,
  make_a_df,
  "Pg12",
  3,
  "state_sales"
)
Local_Sales_Tax <- lapply(
  final_destination,
  make_a_df,
  "Pg13",
  3,
  "local_sales"
)
Business_Tax <- lapply(final_destination, make_a_df, "Pg14", 3, "business")


TN_Tax <- list(
  Income_Tax,
  Motor_Vehicle_Tax,
  Realty_Transfer_Tax,
  State_Sales_Tax,
  Local_Sales_Tax,
  Business_Tax
)


TN_Tax <- lapply(TN_Tax, bind_rows)
TN_Tax <- do.call(bind_rows, TN_Tax)


######## FY 2015 through FY 2016
final_destination <- sort(list.files(final_destination_path))
k <- which(final_destination == "main201506.xlsx")
final_destination <- final_destination[-c(1:k - 1)]
k <- which(final_destination == "main201606.xlsx")
final_destination <- final_destination[-c(k + 1:length(final_destination))]

final_destination <- paste0(final_destination_path, final_destination)

Income_Tax1516 <- lapply(final_destination, make_a_df, "Pg9", 3, "income")
Inherit_Gift_Estate_Tax1516 <- lapply(
  final_destination,
  make_a_df,
  "Pg10",
  3,
  "inherit_gift_estate"
)
Motor_Vehicle_Tax1516 <- lapply(
  final_destination,
  make_a_df,
  "Pg11",
  3,
  "motor_vehicle"
)
Realty_Transfer_Tax1516 <- lapply(
  final_destination,
  make_a_df,
  "Pg12",
  3,
  "realty_transfer_mortgage"
)
State_Sales_Tax1516 <- lapply(
  final_destination,
  make_a_df,
  "Pg13",
  3,
  "state_sales"
)
Local_Sales_Tax1516 <- lapply(
  final_destination,
  make_a_df,
  "Pg14",
  3,
  "local_sales"
)


TN_Tax_2015_2016 <- list(
  Income_Tax1516,
  Inherit_Gift_Estate_Tax1516,
  Motor_Vehicle_Tax1516,
  Realty_Transfer_Tax1516,
  State_Sales_Tax1516,
  Local_Sales_Tax1516
)


TN_Tax_2015_2016 <- lapply(TN_Tax_2015_2016, bind_rows)
TN_Tax_2015_2016 <- do.call(bind_rows, TN_Tax_2015_2016)


######## FY 2001 through FY 2014
### Note switch over to .xlsx from .xls
final_destination <- sort(list.files(final_destination_path))
k <- which(final_destination == "main200106.xls")
final_destination <- final_destination[-c(1:k - 1)]
k <- which(final_destination == "main201406.xlsx")
final_destination <- final_destination[-c(k + 1:length(final_destination))]
### Select June to get EOFY data
#final_destination <- final_destination[grepl("*.06.xls", final_destination)]
final_destination <- paste0(final_destination_path, final_destination)

final_destination_12 <- final_destination[12]
final_destination_1 <- final_destination[-12]

make_a_df_2 <- function(x, pick_a_sheet, skippy, which_tax) {
  date <- ifelse(
    grepl(".xlsx", x),
    substr(x, nchar(x) - 10, nchar(x) - 5),
    substr(x, nchar(x) - 9, nchar(x) - 4)
  )
  sheetyear <- substr(date, 3, 4)
  sheetmonth <- substr(date, 5, 6)
  the_sheet <- paste0(pick_a_sheet, "-", sheetmonth, sheetyear)

  df <- read_excel(x, sheet = the_sheet, skip = skippy)
  df <- df[, c(1:6)]
  df <- df[1:50, ]
  df_1 <- df[, c(1:3)]
  df_2 <- df[, c(4:6)]
  df_names <- c("county", "cm", "eofy")
  names(df_1) <- df_names
  names(df_2) <- df_names
  df_1 <- rbind(df_1, df_2)
  df_1 <- df_1[complete.cases(df_1), ]
  df_1$raw_date <- rep_len(date, nrow(df_1))
  df_1$year <- as.numeric(substr(df_1$raw_date, 1, 4))
  df_1$month <- substr(df_1$raw_date, 5, 6)
  df_1$date <- as.Date(paste0(df_1$year, "-", df_1$month, "-01"))
  df_1$month_numeric <- as.numeric(df_1$month)
  df_1$fiscal_year <- ifelse(df_1$month_numeric >= 7, df_1$year + 1, df_1$year)
  df_1$tax <- rep_len(which_tax, nrow(df_1))
  df_1$county <- toupper(df_1$county)
  df_1$cm <- as.numeric(df_1$cm)
  df_1$eofy <- as.numeric(df_1$eofy)
  return(df_1)
}

Income_Tax0114 <- lapply(final_destination_1, make_a_df_2, "P09", 3, "income")
####Income_Tax_12 <- make_a_df_2(final_destination_12, "P09-0212", 3, "income")
Inherit_Gift_Estate_Tax0114 <- lapply(
  final_destination,
  make_a_df_2,
  "P10",
  3,
  "inherit_gift_estate"
)
Motor_Vehicle_Tax0114 <- lapply(
  final_destination,
  make_a_df_2,
  "P11",
  3,
  "motor_vehicle"
)
Realty_Transfer_Tax0114 <- lapply(
  final_destination,
  make_a_df_2,
  "P12",
  3,
  "realty_transfer_mortgage"
)
State_Sales_Tax0114 <- lapply(
  final_destination,
  make_a_df_2,
  "P13",
  3,
  "state_sales"
)
Local_Sales_Tax0114 <- lapply(
  final_destination,
  make_a_df_2,
  "P14",
  3,
  "local_sales"
)


#### June 2012 Income tax data messed up.  Wrong date on tab for income tax
#### receipts. Has extra set of data underneath main table
Income_Tax_12 <- read_excel(
  "Local_Data/TN_Dept_Rev/main201206.xls",
  sheet = "P09-0212",
  skip = 3
)

date <- "201206"
Income_Tax_12 <- Income_Tax_12[, c(1:6)]
Income_Tax_12 <- Income_Tax_12[1:50, ]
df_1 <- Income_Tax_12[, c(1:3)]
df_2 <- Income_Tax_12[, c(4:6)]
df_names <- c("county", "cm", "eofy")
names(df_1) <- df_names
names(df_2) <- df_names
df_1 <- rbind(df_1, df_2)
df_1 <- df_1[complete.cases(df_1), ]
df_1$raw_date <- rep_len(date, nrow(df_1))
df_1$year <- as.numeric(substr(df_1$raw_date, 1, 4))
df_1$month <- substr(df_1$raw_date, 5, 6)
df_1$date <- as.Date(paste0(df_1$year, "-", df_1$month, "-01"))
df_1$month_numeric <- as.numeric(df_1$month)
df_1$fiscal_year <- ifelse(df_1$month_numeric >= 7, df_1$year + 1, df_1$year)
df_1$tax <- rep_len("income", nrow(df_1))
df_1$county <- toupper(df_1$county)
df_1$cm <- as.numeric(df_1$cm)
df_1$eofy <- as.numeric(df_1$eofy)

Income_Tax_12 <- df_1

TN_Tax_2001_2014 <- list(
  Income_Tax0114,
  Inherit_Gift_Estate_Tax0114,
  Motor_Vehicle_Tax0114,
  Realty_Transfer_Tax0114,
  State_Sales_Tax0114,
  Local_Sales_Tax0114
)


TN_Tax_2001_2014 <- lapply(TN_Tax_2001_2014, bind_rows)
TN_Tax_2001_2014 <- do.call(bind_rows, TN_Tax_2001_2014)
TN_Tax_2001_2014 <- bind_rows(TN_Tax_2001_2014, Income_Tax_12)
TN_Tax_2001_2014$county <- gsub("[0-9]", "", TN_Tax_2001_2014$county)
TN_Tax_2001_2014$county <- gsub("\\.", "", TN_Tax_2001_2014$county)


##### Pull it all together
TN_Tax <- bind_rows(TN_Tax, TN_Tax_2015_2016, TN_Tax_2001_2014)
TN_Tax$cm <- NULL


write_csv(TN_Tax, "tn_tax.csv")
