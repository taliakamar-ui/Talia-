*** Gold Forecasting Project
/********************************************************************
Project: Gold Prices, the U.S. Dollar Index, and Inflation
Purpose: Analyze whether changes in the U.S. dollar and monthly
         inflation improve forecasts of gold prices.

Sample: January 2006 – December 2025
Software: Stata 18

Input:
- Original monthly Excel dataset located in data/raw/

Main procedures:
1. Import and prepare monthly data
2. Generate gold returns, dollar changes, and monthly inflation
3. Calculate descriptive statistics
4. Conduct ADF and KPSS stationarity tests
5. Select VAR lag length
6. Estimate VAR(2) and conduct Granger causality tests
7. Conduct VAR residual diagnostic tests
8. Generate out-of-sample forecasts
9. Compare VAR(2), AR(2), and random-walk forecasts

Outputs:
- Statistical results
- Forecast accuracy measures
- Tables

********************************************************************/

*Import original Excel dataset
import excel "C:\Users\talia\Downloads\Gold_Dollar_Inflation_VAR_Ready.xlsx", sheet("VAR Ready") firstrow clear

*Generate Gold Returns
gen gold_ret = 100*(ln(Gold_Price)-ln(Gold_Price[_n-1]))

*Generate monthly dollar-index changes
gen dollar_chg = 100*(ln(Dollar_Index)-ln(Dollar_Index[_n-1]))

*Generate month-to-month inflation
gen inflation_mom_pct = 100*((CPI/CPI[_n-1])-1)

* Summary statistics
tabstat Gold_Price gold_ret Dollar_Index dollar_chg CPI inflation_mom_pct, statistics(n mean sd min max) columns(statistics)

* Convert daily dates to monthly dates
gen mdate = mofd(Date)
format mdate %tm

* Sort observations chronologically
sort mdate

* Declare monthly time series
tsset mdate

* Generate logarithmic level variables
gen ln_gold = ln(Gold_Price)
gen ln_dollar = ln(Dollar_Index)

* ADF tests at levels: constant and linear trend

foreach lag in 0 3 6 12 {
    display "ADF test: Log Gold Price, lag `lag'"
    dfuller ln_gold, lags(`lag') trend

    display "ADF test: Log Dollar Index, lag `lag'"
    dfuller ln_dollar, lags(`lag') trend
}

* ADF tests at first differences: constant, no trend

foreach lag in 0 3 6 12 {
    display "ADF test: Gold Returns, lag `lag'"
    dfuller gold_ret, lags(`lag')

    display "ADF test: Dollar Changes, lag `lag'"
    dfuller dollar_chg, lags(`lag')

    display "ADF test: Monthly Inflation, lag `lag'"
    dfuller inflation_mom_pct, lags(`lag')
}


*==================================================
* KPSS STATIONARITY TESTS
*==================================================

* Install KPSS if it is not already available
capture which kpss
if _rc {
    ssc install kpss
}

* KPSS tests at levels
* Null hypothesis: trend stationarity

display "KPSS test: Log Gold Price at levels"
kpss ln_gold

display "KPSS test: Log Dollar Index at levels"
kpss ln_dollar

* KPSS tests at first differences
* Null hypothesis: level stationarity

display "KPSS test: Gold Returns"
kpss gold_ret, notrend

display "KPSS test: Dollar Changes"
kpss dollar_chg, notrend


*==================================================
* VAR LAG-ORDER SELECTION
*==================================================

* Compare information criteria using up to 12 lags

varsoc gold_ret dollar_chg inflation_mom_pct, maxlag(12)

*==================================================
* VAR(2) MODEL ESTIMATION
*==================================================

* Estimate using the training sample:
* January 2006 through December 2020

var gold_ret dollar_chg inflation_mom_pct if mdate <= tm(2020m12), lags(1/2)

*Granger-Causality test

vargranger

*Residual Autocorrelation test

varlmar, mlag(12)

* Out-of-Sample Forecasting

fcast compute f_, step(60)

gen var2_gold_price_fc = .
replace var2_gold_price_fc = Gold_Price if mdate == tm(2020m12)
replace var2_gold_price_fc = L.var2_gold_price_fc * exp(f_gold_ret/100) if inrange(mdate, tm(2021m1), tm(2025m12))

* Gold-only AR(2) model
arima gold_ret if mdate <= tm(2020m12), ar(1/2)

* Forecast gold returns from January 2021
predict goldonly_ret_fc, y dynamic(tm(2021m1))

* Reconstruct gold prices from forecast returns
gen goldonly_price_fc = .
replace goldonly_price_fc = Gold_Price if mdate == tm(2020m12)
replace goldonly_price_fc = L.goldonly_price_fc * exp(goldonly_ret_fc/100) if inrange(mdate, tm(2021m1), tm(2025m12))

* Random-walk benchmark: hold December 2020 gold price constant
summarize Gold_Price if mdate == tm(2020m12), meanonly
gen rw_price_fc = r(mean) if inrange(mdate, tm(2021m1), tm(2025m12))

count if !missing(rw_price_fc)
summarize rw_price_fc

*Calculating Forecast Errors

gen error_var = Gold_Price - var2_gold_price_fc if inrange(mdate, tm(2021m1), tm(2025m12))
gen abs_var = abs(error_var)
gen sq_var = error_var^2

gen error_ar = Gold_Price - goldonly_price_fc if inrange(mdate, tm(2021m1), tm(2025m12))
gen abs_ar = abs(error_ar)
gen sq_ar = error_ar^2

gen error_rw = Gold_Price - rw_price_fc if inrange(mdate, tm(2021m1), tm(2025m12))
gen abs_rw = abs(error_rw)
gen sq_rw = error_rw^2

count if !missing(error_var)
count if !missing(error_ar)
count if !missing(error_rw)

*Calculating MAE and RMSE

summarize abs_var
summarize sq_var
display sqrt(r(mean))

summarize abs_ar
summarize sq_ar
display sqrt(r(mean))

summarize abs_rw
summarize sq_rw
display sqrt(r(mean))
