# Weather Forecast Data Pipeline & Analysis

## Project Overview
This project implements an End-to-End Extract, Transform, and Load (ETL) pipeline to fetch real-time 5-day / 3-hour weather forecast data for multiple global cities (London, Nairobi, and New York) using the OpenWeather API. The pipeline cleanses the JSON payload, standardizes data types, transforms nested fields into a flat tabular format, performs exploratory data analysis (EDA), and exports the curated dataset for reporting.

## Data Source
* **Source Name**: OpenWeather API (`/data/2.5/forecast` endpoint)
* **Format**: JSON
* **Coverage**: 5-day weather forecast with 3-hour step intervals (40 forecast points per city)
* **Target Cities**: London, Nairobi, New York

## ETL Process
1. **Extraction (E)**:
   * Programmatically queried the OpenWeather forecast endpoint for each specified city using HTTP GET requests (`requests` library).
   * Received a raw JSON structure containing city metadata (coordinates, timezone, sunrise/sunset) and a list of forecast intervals.

2. **Transformation (T)**:
   * **Parsing**: Iterated through the `list` array within the response to parse key attributes: Temperature, Humidity, Weather Condition, Wind Speed, and ISO Timestamp (`dt_txt`).
   * **Formatting**: Applied string title-casing to weather descriptions and structured records into standard schema columns.
   * **Type Conversion**: Converted the `Date and Time` string field into a native pandas `datetime64[ns]` type to support temporal operations.

3. **Loading (L)**:
   * Structured the transformed records into a pandas `DataFrame` (120 total records).
   * Exported the final processed data locally to `weather.csv` for downstream consumption.

## Tools Used
* **Programming Language**: Python
* **Data Processing & ETL**: Pandas
* **API Requests & Serialization**: `requests`, `json`
* **Data Visualization & Analytics**: `matplotlib.pyplot`, `seaborn`, `plotly.express`

## Steps Taken
1. Configured API access parameters and defined target city parameters.
2. Formatted API requests to retrieve metric-unit measurements (`units=metric`).
3. Executed loop queries across target locations and appended extracted fields into a normalized dictionary list.
4. Converted raw dictionary lists into a Pandas DataFrame (`120 rows × 6 columns`).
5. Evaluated dataset completeness (`df.info()`) and converted date/time columns to Pandas datetime format.
6. Exported clean records to CSV format (`weather.csv`).
7. Conducted summary statistical analysis (`df.describe()`), evaluated feature skewness, and generated visual metric distributions.

## Daily & Hourly Trend Analysis
The analytical pipeline evaluated daily temporal patterns and hourly 3-hour forecast cycles to capture macro trends and intra-day variations across the three cities.

### 1. Daily Aggregations (By Date)
* **Average Temperature by Date**: Aggregations showed distinct thermal bands for each location. New York consistently recorded higher daily peaks compared to Nairobi and London, while London displayed the lowest daily average curve across the 5-day horizon.
* **Average Humidity by Date**: Showed an inverse relationship with temperature curves. Nairobi and London maintained higher average humidity levels across all dates, whereas New York exhibited lower relative daily humidity levels.
* **Average Wind Speed by Date**: Tracked coastal and localized pressure shifts. London and New York displayed higher daily mean wind speeds with noticeable fluctuations, whereas Nairobi showed steady, lower wind speed trajectories across the period.

### 2. Intra-day Aggregations (By Time)
* **Average Temperature by Time**: Evaluated 3-hour intervals over the 24-hour daily cycle (00:00 to 21:00 UTC). Temperatures peaked across all locations between 12:00 UTC and 15:00 UTC due to maximum diurnal solar heating, dropping to their lowest points between 00:00 UTC and 03:00 UTC.
* **Average Humidity by Time**: Followed a consistent inverse daily curve, reaching peak relative humidity in the early morning hours (03:00–06:00 UTC) and dropping to daily minimums during peak afternoon heating (12:00–15:00 UTC).
* **Average Wind Speed by Time**: Showed afternoon intensification across New York and London, where thermal mixing led to stronger wind speeds during peak day hours, stabilizing into calmer atmospheric conditions overnight.

## Key Findings
* **Dataset Scale**: Successfully processed **120 complete entries** with no null values across all 6 target attributes[cite: 1].
* **Temperature Metrics**: Observed a broad thermal range spanning from **12.87°C** to **35.58°C**, with an average temperature of **22.72°C** across all forecast points[cite: 1].
* **Atmospheric Conditions**: 
  * Average Humidity stood at **51.95%** (ranging from **15%** to **87%**)[cite: 1].
  * Wind speeds averaged **3.18 m/s** (peaking at **7.32 m/s**)[cite: 1].
* **Distribution Profile**: Skewness analysis indicated near-symmetric distribution for Temperature (**0.049**) and Humidity (**0.162**), with Wind Speed showing slight right-skewness (**0.519**)[cite: 1].

## Demo Link
* https://www.loom.com/share/59fe467e5db3494e9bfdc7fa510dfb84