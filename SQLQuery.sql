-- Checking the data
SELECT * 
FROM [Portfolio Project].dbo.ipums_math_majors_clean
ORDER BY MULTYEAR;

-- Select data we will be using
SELECT YEAR, PERWT, SEX, AGE, RACE, EDUCD, DEGFIELD, EMPSTAT, OCC, IND, INCWAGE
FROM [Portfolio Project].dbo.ipums_math_majors_clean;

-- Data exploration
SELECT COUNT(*) AS row_count, SUM(PERWT) AS weighted_population
FROM [Portfolio Project].dbo.ipums_math_majors_clean;

-- Major-level population summary
SELECT DEGFIELD, COUNT(*) AS sample_size, SUM(PERWT) AS weighted_population
FROM [Portfolio Project].dbo.ipums_math_majors_clean
GROUP BY DEGFIELD
ORDER BY weighted_population DESC;

-- Employment status by major
SELECT DEGFIELD, EMPSTAT, COUNT(*) AS sample_size, SUM(PERWT) AS weighted_population
FROM [Portfolio Project].dbo.ipums_math_majors_clean
GROUP BY DEGFIELD, EMPSTAT
ORDER BY DEGFIELD, weighted_population DESC;

-- Unemployment rate by major
SELECT DEGFIELD, 
SUM(CASE WHEN EMPSTAT = 'Unemployed' THEN PERWT ELSE 0 END) * 1.0 
/ NULLIF(
SUM(CASE WHEN EMPSTAT IN ('Employed','Unemployed') THEN PERWT ELSE 0 END),
0) AS unemployment_rate
FROM [Portfolio Project].dbo.ipums_math_majors_clean
WHERE EMPSTAT IN ('Employed', 'Unemployed')
GROUP BY DEGFIELD
ORDER BY unemployment_rate DESC;

-- Mean wage income by major
SELECT DEGFIELD,
SUM(INCWAGE * PERWT) / NULLIF(SUM(PERWT), 0) AS weighted_mean_wage,
COUNT(*) AS sample_size,
SUM(PERWT) AS weighted_population
FROM [Portfolio Project].dbo.ipums_math_majors_clean
WHERE EMPSTAT = 'Employed' AND INCWAGE > 0
GROUP BY DEGFIELD
ORDER BY weighted_mean_wage DESC;

-- 