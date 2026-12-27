# Banking Fraud Detection Analytics

## Project Overview
An end-to-end banking fraud detection analytics project focused on identifying fraudulent transaction patterns, analysing transaction behaviour, and generating actionable business insights.

The project uses Python for data cleaning and validation, MySQL for exploratory data analysis, and Power BI for interactive dashboard development.

## Objectives
- Analyse banking transaction patterns.
- Identify fraudulent transactions and their characteristics.
- Examine fraud across transaction types and amount categories.
- Investigate sender and receiver account behaviour.
- Analyse transaction balance differences.
- Develop business recommendations to strengthen fraud monitoring.

## Tools & Technologies
- **Python:** Data cleaning and validation using Pandas.
- **MySQL:** Data storage, SQL queries, and exploratory data analysis.
- **Power BI:** Interactive dashboards and visual analysis.
- **Jupyter Notebook:** Python development environment.

## Project Workflow
1. Dataset inspection and selection.
2. Data cleaning and validation using Python.
3. Importing cleaned data into MySQL.
4. Exploratory Data Analysis using SQL.
5. Business insight generation.
6. Dashboard creation using Power BI.
7. Final project reporting and recommendations.

## Dataset
- Records analysed: 49,997 transactions.
- Fraudulent transactions: 100.
- Legitimate transactions: 49,897.
- Fraud percentage: 0.20%.

The analysis uses a subset of the original simulated transaction dataset.

## Key Findings
- Fraudulent transactions were observed in TRANSFER and CASH_OUT transaction types.
- TRANSFER had a higher fraud rate than CASH_OUT in the analysed sample.
- High-value fraud transactions contributed the majority of the total fraud amount.
- One receiver account received two fraudulent transactions.
- Balance differences revealed variations in sender and receiver transaction behaviour.

## Power BI Dashboard
The Power BI dashboard contains three pages:
1. Fraud Overview
2. Transaction Risk Analysis
3. Account & Balance Analysis

Refer to the dashboard PDF in `04_PowerBI_Dashboard` for visual results. The `.pbix` file is also provided for downloading and exploring the report in Power BI Desktop.

## Business Recommendations
- Strengthen monitoring of TRANSFER and CASH_OUT transactions.
- Apply additional review to high-value transactions.
- Monitor receiver accounts associated with repeated suspicious activity.
- Investigate unusual sender and receiver balance differences.
- Use risk-based transaction monitoring to prioritise suspicious activity.

## Project Structure
- `01_Dataset` – Raw transaction dataset.
- `02_Python_Cleaning` – Python cleaning notebook and Cleaned Transaction dataset.
- `03_SQL_Analysis` – SQL queries & analysis and business insights.
- `04_PowerBI_Dashboard` – Power BI dashboard files.
- `05_Project_Report` – Final report.

## Limitations
- The analysis uses 49,997 records rather than the full original dataset.
- The dataset is simulated and does not represent actual banking transactions.
- This project focuses on descriptive analytics and business intelligence; it does not implement a machine learning fraud prediction model.

## Conclusion
This project demonstrates an end-to-end data analytics workflow, combining Python, SQL, and Power BI to investigate banking fraud patterns and translate analytical findings into business recommendations.
