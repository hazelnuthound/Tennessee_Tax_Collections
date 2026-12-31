# Tennessee_Tax_Collections
Creates a long time series of Tennessee Department of Revenue tax collection data.  

## Contents
- [Background & Data Sources](#background--data-sources)
- [Scripts, Outputs, & Variables](#scripts-outputs--variables)
- [Application: Food Tax Collections](#application-food-tax-collections)
- [Alternate Data Source](#alternate-data-source)
- [Extensions](#extensions)

## Background & Data Sources
The [Named Link](https://www.tn.gov/revenue.html "Tennessee Department of Revenue") ("TNDOR")[Named Link] (https://www.tn.gov/revenue/tax-resources/tax-collections-information/monthly-fiscal-year-collections.html) "releases data on tax collections on a monthly basis".  The earliest data availble on the TNDOR website as of December 2026 is for the month of January 2004.  Data back to July 1998 is available through [Named Link](https://archive.org/) "archive.org". All spreadsheets used to generate the output datasets are available in the Data directory of this repository.  

The TNDOR tax data is provided in Excel spreadsheets.  The readxl::read_excel function requires both the filename and name of the spreadsheet tab to import data in a multi-tab spreadsheet.  If the filenames and spreadsheet tabs are consistently named, then importing data from all monthly releases (over 300) files is relatively trivial using an function in the apply family.  Unfortunately, there are inconsistencies in the naming strucuture of the TNDOR data.  Addressing the naming of spreadsheet tabs is the largest portion of the codebase.

## Scripts, Outputs, & Variables
The general approach of the codebase is to create a general function to import the data using the read_excel function.  The general function is then used in conjunction with a the *purrr:pmap* function and and a dataframe of variables that address the differentiated naming conventions used in the Excel spreadsheet tabs. 

The TNDOR data contains distinct sheets for monthly collections and cummulative fiscal year to date collections.  The codebase reads the monthly data and calculates the fiscal year to date values from the monthly data.  The codebase does not read the cummulative fiscal year to date data from the spreadsheets.  Tennessee's fiscal year runs from July 1 to June 30.  For example, the data for the month of July 2026 and June 2027 are in fiscal year 2027.  

The codebase comprises three primary scripts to assemble long timeseries datasets from the TNDOR data.
1. create_county_tax_df.R - creates a long time series of county tax collection data.
2. create_state_tax_df.R - creates a long time series of state tax collection data.
3. create_state_tax_detail_df.R - creates a long time series of state tax collection data by detailed tax type.
The create_state_tax_detail_df.R depends on the file unified_tax_names.csv.

The Output directory contains three csv files: 
1. tn_county_tax.csv 
2. state_tax_collection.csv 
3. state_tax_collection_detail.csv 
These files, respectively, are from the data scripts listed above.

Within each dataset are the following variables: 

<ins>tn_county_tax.csv</ins>
1. county (The county name "TOTAL" is used in the TNDOR data as the sum of all counties)
2. date - In date format yyyy-mm-dd
3. fiscal_year - Derived from the date variable  
4. tax - Some taxes are not available for all months. Takes on the following values:
    a. income       
    b. inheritance
    c. motor_vehicle
    d. realty - Realty Transfer & Mortgage tax
    e. state_sales   
    f. local_sales   
    g. business - State & Local Business tax   
    h. mixed_drink - Mixed Drink tax (Liquor By The Drink)  
5. measure - Takes on the following values:
    a. current_month - The value of the tax for the month of the date variable
    b. fiscal_ytd - The cumulative value of the tax for the fiscal year to date of the date variable
6. value - Measured in nominal dollars 

<ins>tn_state_tax.csv</ins> 
1. tax - tas as read from spreadsheet
2. date - In date format yyyy-mm-dd
3. fiscal_year - Derived from the date variable
4. tax_grouping_2026 - allows grouping of taxes in terms of the 2026 grouping of taxes  
5. measure - Takes on the following values:
    a. current_month - The value of the tax for the month of the date variable
    b. fiscal_ytd - The cumulative value of the tax for the fiscal year to date of the date variable
6. value - Measured in nominal dollars

<ins>tn_state_tax_detail.csv</ins> 
1. tax - tax as read from spreadsheet
2. date - In date format yyyy-mm-dd             
3. fiscal_year - Derived from the date variable      
4. tax_grouping - Sorts a specific tax into a broader category. Takes on the following values:
    a. Franchise             
    b. Excise                
    c. Income                 
    d. IGE - Inheritance, Gift & Estate tax                    
    e. Gas                   
    f. PetroleumSpecial - Petroleum Special tax       
    g. Tobacco                
    h. Beer                   
    i. MVR - Motor Vehicle Registration                    
    j. MotorVehicleTitle - Motor Vehicle Title Fee     
    k. MixedDrink - Mixed Drink Tax (Liquor by the Drink)              
    l. Business               
    m. Privilege              
    n. GrossReceipts - Gross Receipts tax         
    o. TVAInLieu - TVA In Lieu of tax              
    p. AlcoholicBeverages - Alcoholic Beverage tax (Beer, Wine, Liquor)     
    q. CoinAmusement - Coin Amusement tax         
    r. Sales                  
    s. MotorVehicleFuel - Motor Vehicle Fuel tax      
    t. CoalSeverance - Coal Severance tax         
    u. GasOilSeverance - Gas & Oil Severance tax      
    v. GrandTotal - Grand Total of all taxes in the TNDOR data             
    w. UnauthorizedSubstance - Unauthorized Substance tax  
    x. F&E - Franchise & Excise tax                   
    y. LocalSales - Local Sales tax            
    z. LocalBusiness - Local Business tax          
    aa. Mineral                
    ab. TotMisc - Total Miscellaneous tax                
    ac. InsuranceVerification - Insurance Verification tax  
    ad. Hemp    
5. tax_detail - tax detail as read from spreadsheet
6. description - tax description as read from spreadsheet     
7. tax_grouping_2026 - allows grouping of taxes in terms of the 2026 grouping of taxes
8. measure - Takes on the following values:
    a. current_month - The value of the tax for the month of the date variable
    b. fiscal_ytd - The cumulative value of the tax for the fiscal year to date of the date variable           
9. value - Measured in nominal dollars        

## Application: Food Tax Collections
The script food_tax_graphs.R creates a graph of monthly collections of the state food tax.  The graph also recognizes the prevailing state food tax rate in effect and the food tax holidays in 2022 & 2024.  The output of the script, food_tax_graph.png can be found in the Output folder.

## Alternate Data Source
The TNDOR provides another source of county level tax data.  The advantage of the alternate data source is that it provides more detail of county tax collections.  The disadvantages are (1) a more limited time span (from ) and (2) a relatively difficult process to acquire and read the provided data.

Below are the steps to download and import the data into R:
1. Go to the [Named Link](https://www.tn.gov/revenue/tax-resources/tax-collections-information/tax-collections-dashboards/monthly-tax-collection-by-county.html "TNDOR Monthly Tax Collection by County dashboard")
2. On the top left corner of the map, make sure the graphic reads "View Data By Calendar Year".  This is my preference.  If you prefer fiscal years from the outset, click the graphic until it reads "View Data By Fiscal Year".
3. Click the "View printable version" graphic at the top right of the map.
4. Click the "Fiscal Year" or "Calendar Year" dropdown menu and select "All".
5. Click download. I selected the download in csv format.
6. The csv is not encoded as a standard UTF-8 file.  Rather, it is encoded as UTF-16LE. Further, the file is tab delimited.  You will need to use *readr::read_delim* or base *read.delim* to import the data.  To account for the encoding, add the code *locale = locale(encoding = "UTF-16LE"* if you are using read.delim add *fileEncoding = "UTF-16LE"*.
7. The dataframe will have dates as column names.  Have fun pivoting it into something useful.

If you write the code to make the data usable, the dataset will span back to March 2017.  The alternate data overlaps the datset created above on (1) state sales tax; (2) local sales tax; (3) business tax; & (4) mixed drink. The alternate data contains income tax data for time periods where it is omited from the spreadsheet data.  The alternate data does not include data on (1) inheritance tax; (2) motor vehicle tax; & (3) realty transfer & mortgage tax.  

The alternate data adds the following:
1. CBID            
2. Coal            
3. Local Occupancy      
4. Mineral              
5. Motor Fuel     
6. Oil & Gas       
7. Privilege            
8. Tobacco        

## Extensions
There are two primary extensions of the data that are feasible.  First, the scope of taxes collected by county can be augmented by combining the spreadsheet-based dataset in this repository with the alternate data source discussed above.  The second extension is processing the data on sales and use tax collected by industrial classification.

