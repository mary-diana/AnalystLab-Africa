# Services vs Merchandise Trade --- WDI Analysis

## Project Overview

This project analyzes whether service exports expanded faster than
merchandise exports between **2000 and 2024**, and examines the
composition of selected service exports.

### Research Question

**Has the expansion of global transport, travel, and financial service
trade outperformed physical merchandise trade growth from 2000 to
2024?**

## Indicators Used

  ------------------------------------------------------------------------
  Indicator                            WDI Code
  ------------------------------------ -----------------------------------
  Service exports (BoP, current        `BX.GSR.MRCH.CD`
  US$) | `BX.GSR.NFSV.CD` |            
  | Goods exports (BoP, current US$)   

  Transport services (% of service     `BX.GSR.TRAN.ZS`
  exports)                             

  Travel services (% of service        `BX.GSR.TRVL.ZS`
  exports)                             

  Insurance and financial services (%  `BX.GSR.INSF.ZS`
  of service exports)                  
  ------------------------------------------------------------------------

## Key Results

The notebook reports a **Service CAGR of 7.30%** and a **Goods CAGR of
6.34%** for 2000--2024. Services therefore had a **0.96 percentage-point
CAGR advantage**.

Regional service-export CAGR reported in the notebook:

  Region Code       CAGR
  ------------- --------
  SAS             13.42%
  CEB              9.15%
  ECS              7.25%
  AFE              7.24%
  EAS              7.09%
  SSF              7.06%
  LCN              6.56%
  AFW              6.47%
  NAC              5.84%

Service composition among the three selected categories:

  Period         Insurance & Financial   Transport   Travel
  ------------ ----------------------- ----------- --------
  Pre-COVID                     19.48%      32.78%   47.75%
  COVID                         29.56%      43.67%   26.77%
  Post-COVID                    21.70%      38.03%   40.28%

## Data Cleaning

The notebook started with **396,970 rows and 70 columns**, selected the
five relevant indicators, restricted the analysis to **2000--2024**,
reshaped annual columns into long format, and calculated missing-value
percentages.

Missingness across 2000--2024 was:

-   Service exports: **16.38%**
-   Goods exports: **16.62%**
-   Transport: **18.49%**
-   Travel: **18.40%**
-   Insurance & Financial: **22.91%**

Missing values were not blanket-filled in the notebook.

## Recommendations

1.  Diversify service exports across travel, transport, and financial
    services.
2.  Invest in resilient transport, logistics, and digital
    infrastructure.
3.  Strengthen tourism resilience because travel was strongly affected
    during COVID.
4.  Expand digitally delivered and financial services.
5.  Benchmark regions with stronger service-export growth.
6.  Improve data completeness and avoid treating missing observations as
    zero.
7.  Use the Power BI dashboard for continuous monitoring of service and
    merchandise trade.

## Power BI Dashboard

Recommended KPIs:

-   Service Exports
-   Merchandise Exports
-   Service CAGR
-   Goods CAGR
-   Service-to-Merchandise Ratio
-   CAGR Advantage
-   Service Growth
-   Goods Growth

Recommended visuals include service-vs-merchandise trends, annual growth
comparison, service-to-merchandise ratio, service composition, regional
CAGR, and COVID-period comparisons.

## Methodological Limitation

The notebook's global totals are calculated by summing observations by
year. The WDI extract contains both countries and aggregate/region
observations. Including both can cause double-counting. Therefore, the
reported global CAGR figures should be treated as the results of the
notebook's aggregation method. For publication-quality global totals,
aggregate regional observations should be excluded or a clearly defined
country-only set should be used.

## Source

World Development Indicators (WDI), World Bank. Analysis based on
`WDIanalysis.ipynb`.
