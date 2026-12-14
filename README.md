The project examines the relationship that gold returns have on the monthly change in the dollar index and the month-to-month inflation rate. 
The sample data is from January 2006 to December 2025, entailing 240 observations.
The project is econometric time series analysis where the Vector Autoregression (VAR) model is used.
Stationarity was tested using ADF and KPSS tests. 
Our variables were not stationary in levels but were mostly stationary at first differences. 
The AIC and FPE selected two lags, while the HQIC and SBIC selected one. The VAR(2) model was selected. 
There was no evidence of autocorrelation in the VAR(2) residuals at the 5% significance level. 
The VAR(2) model was compared with the gold-only AR(2) and the random-walk benchmark.
Research Question: Do changes in the U.S. dollar and the monthly inflation rate improve forecasts on gold returns?
Results indicate that both the VAR(2) and gold-only AR(2) model outperformed the random-walk benchmark.
The VAR(2) and gold-only AR(2) models had similar forecasting accuracy. 

Data Sources for the three variables: 
1. U.S. dollar index
Board of Governors of the Federal Reserve System. (n.d.). Real broad dollar index (RTWEXBGS) [Data set]. Federal Reserve Bank of St. Louis, FRED., from https://fred.stlouisfed.org/series/RTWEXBGS
2. Consumer Price Index
U.S. Bureau of Labor Statistics. (n.d.). Consumer Price Index for all urban consumers: All items in U.S. city average (CPIAUCSL) [Data set]. Federal Reserve Bank of St. Louis, FRED., from https://fred.stlouisfed.org/series/CPIAUCSL
3. Gold futures prices
Yahoo Finance. (n.d.). Gold futures (GC=F): Historical data [Data set]., from https://finance.yahoo.com/quote/GC%3DF/history/

Software Requirements: Stata 18 and Microsoft Excel 
How to Replicate the Analysis:
Download the repository.
Open the Stata do-file located in the "code/" folder and run it. The script will import the original Excel dataset from "data/raw/".
Statistical results and graphs will be generated in "output". 


Gold-Price-Forecasting/
--README.md
--data/
   --raw/
   --clean/
--code/
--output/
   --figures/
   --tables/
--paper/
--dashboard/

## Repository Structure

```text
Talia-/
├── README.md
├── code/
│   └── Analysis_Gold_Forecasting.do
├── data/
│   ├── raw/
│   └── clean/
├── output/
│   ├── figures/
│   └── tables/
└── paper/
    └── Gold Forecasting Project.pdf
```



