# Tennessee_Tax_Collections
Creates a long time series of Tennessee Department of Revenue tax collection data.  

The [Named Link](https://www.tn.gov/revenue.html "Tennessee Department of Revenue") ("TNDOR")[Named Link] (https://www.tn.gov/revenue/tax-resources/tax-collections-information/monthly-fiscal-year-collections.html) "releases data on tax collections on a monthly basis".  The earliest data availble on the TNDOR website as of December 2026 is for the month of January 2004.  Data back to July 1998 is available through [Named Link](https://archive.org/) "archive.org". 

The TNDOR tax data is provided in Excel spreadsheets.  The readxl::read_excel function requires both the filename and name of the spreadsheet tab to import data in a multi-tab spreadsheet.  If the filenames and spreadsheet tabs are consistently named, then importing data from all monthly releases (over 300) files is relatively trivial using an function in the apply family.  Unfortunately, there are inconsistencies in the naming strucuture of the TNDOR data.  Addressing the naming of spreadsheet tabs is the largest portion of the codebase. 

The general approach of the codebase is to create a general function to import the data using the read_excel function.  The general function is then used in conjunction with a the purrr:pmap function and and a dataframe of variables that address the differentiated naming conventions used in the Excel spreadsheet tabs to assemble a unified dataset. 

The codebase comprises three primary scripts to assemble long timeseries datasets from the TNDOR data.
1. create_county_tax_df.R - creates a long time series of county tax collection data.
2. create_state_tax_df.R - creates a long time series of state tax collection data.
3. create_state_tax_detail df.R - creates a long time series of state tax collection data by tax type.

In the Output directory are three csv files that are the output of the three scripts. The files are: 
1. tn_county_tax.csv 
2. state_tax_collection.csv 
3. state_tax_collection_detail.csv. 
These files, respectively, are from the data scripts listed above. 

Within each dataset are the following variables: 

<ins>tn_county_tax.csv</ins>
1. county
2. date
3. fiscal_year
4. tax
5. measure
6. value

<ins>state_tax_collection.csv</ins> 
1. tax
2. date
3. fiscal_year
4. tax_grouping_2026
5. measure
6. value

<ins>state_tax_collection_detail.csv</ins> 
1. tax
2. date             
3. fiscal_year      
4. tax_grouping   
5. tax_detail 
6. description      
7. tax_grouping_2026
8. measure           
9. value         

The TNDOR provides the tax data in two measures: monthly and cumulative fiscal year.  These formats are captured in the variable measure, which takes on two values: (1) current_month and (2) fiscal_ytd.  I caluculate the value of fiscal_ytd rom the montly data.  I do not explicity read the sheets that presenet the cummulative year to date data from the spreadsheets. 



March 2017, includes some taxes not available in the monthly spreadsheet data.  Unfortunately, is does not include motor vehicle or realty taxes. 
Go to Tax Collections & Reporting https://www.tn.gov/revenue/tax-resources/tax-collections-information.html

Go to Tax Collections Dashboards https://www.tn.gov/revenue/tax-resources/tax-collections-information/tax-collections-dashboards.html

Go to Monthly Tax Collection by County https://www.tn.gov/revenue/tax-resources/tax-collections-information/tax-collections-dashboards/monthly-tax-collection-by-county.html


Choose Fiscal or Calendar Year data presentation.  Look near the top left corner of the map of Tennessee.

Click "View Printable Version". Look near the top right corner of the map of Tennessee. 

On the pulldown for Year, choose "All".

Click "Download Data". Select to download the data in csv format.  Note that the csv file is not encoded at UTF-8 but is encoded as UTF-16.  The read_csv function will throw an error unless the proper encoding is specified.
