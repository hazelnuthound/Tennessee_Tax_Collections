# Tennessee_Tax_Collections
Creates a long time series of Tennessee Department of Revenue tax collection data.  

The [Named Link](https://www.tn.gov/revenue.html "Tennessee Department of Revenue") ("TNDOR") release data on tax collections on a monthly basis.  The earliest data availble on the TNDOR website as of November 2026 is for January 2004.  Data back to July 1998 is available through archive.org. 

The TNDOR tax data is stored in Excel spreadsheets.  The read_excel function requires both the filename and name of the spreadsheet tab to import data.  If the filenames and spreadsheet tabs are consistently named, then importing data from all (over 300) files is relatively trivial.  Unfortunately, there are inconsistencies in the naming strucuture.  Dealing with the naming of spreadsheet tabs is the largest portion of the codebase.

The script create_county_tax_df.R imports six tax measures for each monthly data file. 

str_detect(str_to_lower(tax), "income") ~ "income",
    Inheritance, Gift and Estate  - inheritance 
    Business - business
      state sales") ~ "state_sales",
      "local sales") ~ "local_sales",
     "realty") ~ "realty",
   "motor vehicle") ~ "motor_vehicle",
    "mixed drink") ~ "mixed_drink",


March 2017, includes some taxes not available in the monthly spreadsheet data.  Unfortunately, is does not include mototr vehicle or realty taxes. 
Go to Tax Collections & Reporting https://www.tn.gov/revenue/tax-resources/tax-collections-information.html

Go to Tax Collections Dashboards https://www.tn.gov/revenue/tax-resources/tax-collections-information/tax-collections-dashboards.html

Go to Monthly Tax Collection by County https://www.tn.gov/revenue/tax-resources/tax-collections-information/tax-collections-dashboards/monthly-tax-collection-by-county.html


Choose Fiscal or Calendar Year data presentation.  Look near the top left corner of the map of Tennessee.

Click "View Printable Version". Look near the top right corner of the map of Tennessee. 

On the pulldown for Year, choose "All".

Click "Download Data". Select to download the data in csv format.  Note that the csv file is not encoded at UTF-8 but is encoded as UTF-16.  The read_csv function will throw an error unless the proper encoding is specified.
