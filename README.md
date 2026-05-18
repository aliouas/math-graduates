# Math Graduates Labor Market Analysis

This project analyzes labor market outcomes for U.S. adults with degrees in **Mathematics and Statistics**. It uses weighted individual-level data to examine where math graduates are concentrated, how their wages compare across groups, and what their employment outcomes look like by state, occupation, industry, education level, sex, and race.

An interactive Tableau dashboard is available here:

[View the Math Graduates Dashboard](https://public.tableau.com/app/profile/souha.alioua/viz/MathGraduatesDashboard/Overview)

## Project Overview

The purpose of this project is to better understand the labor market profile of Mathematics and Statistics graduates in the United States.

The analysis focuses on adults ages **25 to 65** and uses person-level weights to produce population-level estimates.

Key questions explored in this project include:

- Which states have the highest share of Mathematics and Statistics graduates?
- What is the weighted median wage for math graduates?
- How does the median wage for math graduates compare to other degree fields?
- What is the unemployment rate among math graduates?
- Which occupations employ the most math graduates?
- Which industries employ the most math graduates?
- How do wages vary by occupation, educational attainment, sex, and race?

## Repository Structure

```text
math-graduates/
│
├── notebooks/          # Jupyter notebooks for data cleaning and analysis
├── SQLQuery.sql        # SQL Server queries for weighted summaries and labor market metrics
├── README.md           # Project documentation
└── .gitignore
```

## Tools Used

- Python
- Pandas
- NumPy
- SQL Server
- Jupyter Notebook
- Tableau Public

## Dashboard

The final visualization was created in Tableau Public.

[View Dashboard](https://public.tableau.com/app/profile/souha.alioua/viz/MathGraduatesDashboard/Overview)

The dashboard summarizes key labor market outcomes for Mathematics and Statistics graduates, including geographic concentration, wage outcomes, employment patterns, and demographic breakdowns.

## Dataset

The analysis uses a cleaned individual-level dataset with demographic, educational, employment, occupation, industry, wage, and person-weight variables.

Main variables used in the analysis include:

| Variable | Description |
|---|---|
| `YEAR` | Survey year |
| `STATEFIP` | State FIPS code |
| `state_name` | State name |
| `PERWT` | Person-level survey weight |
| `SEX` | Sex |
| `AGE` | Age |
| `RACE` | Race |
| `EDUCD` | Educational attainment |
| `DEGFIELD` | Degree field |
| `EMPSTAT` | Employment status |
| `OCC` | Occupation |
| `IND` | Industry |
| `INCWAGE` | Wage income |
