-- Check imported data
SELECT * FROM [Math Graduates].dbo.math_graduates
ORDER BY 2;

-- Select data we are using
SELECT YEAR, STATEFIP, state_name, PERWT, SEX, AGE, RACE, EDUCD, DEGFIELD, EMPSTAT, OCC, IND, INCWAGE
FROM [Math Graduates].dbo.math_graduates
WHERE AGE BETWEEN 25 AND 65
ORDER BY 2;

-- Math graduates by state
SELECT state_name, SUM(PERWT) AS total_graduates, SUM(CASE WHEN DEGFIELD = 'Mathematics and Statistics' THEN PERWT ELSE 0 END) AS total_math_graduates, SUM(CASE WHEN DEGFIELD = 'Mathematics and Statistics' THEN PERWT ELSE 0 END)/SUM(PERWT) * 100 AS math_graduate_share
FROM [Math Graduates].dbo.math_graduates
WHERE AGE BETWEEN 25 AND 65
GROUP BY state_name
ORDER BY math_graduate_share DESC;

-- Math Median Wage
WITH math_wage AS (
SELECT INCWAGE, PERWT FROM [Math Graduates].dbo.math_graduates
WHERE DEGFIELD = 'Mathematics and Statistics' AND AGE BETWEEN 25 AND 65 AND EMPSTAT = 'Employed' AND INCWAGE > 0 AND INCWAGE IS NOT NULL AND PERWT IS NOT NULL
),
weighted_wages AS (
SELECT INCWAGE, PERWT, SUM(PERWT) OVER (ORDER BY INCWAGE ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS cumulative_weight, SUM(PERWT) OVER () / 2.0 AS cutoff
FROM math_wage
)
SELECT TOP 1 INCWAGE AS weighted_median_math_wage
FROM weighted_wages
WHERE cumulative_weight >= cutoff;

-- Unemployment Rate
WITH labor_force AS (
SELECT EMPSTAT, PERWT FROM [Math Graduates].dbo.math_graduates
WHERE DEGFIELD = 'Mathematics and Statistics' AND AGE BETWEEN 25 AND 65 AND EMPSTAT IN ('Employed', 'Unemployed') AND PERWT IS NOT NULL
),
unemployment AS (
SELECT 
	SUM(CASE WHEN EMPSTAT = 'Unemployed' THEN PERWT ELSE 0 END) AS unemployed,
	SUM(PERWT) AS labor_force,
	SUM(CASE WHEN EMPSTAT = 'Unemployed' THEN PERWT ELSE 0 END) * 100.0 / SUM(PERWT) AS unemployment_rate
FROM labor_force
)
SELECT * FROM unemployment;

-- Math graduates by occupation
SELECT OCC, SUM(PERWT) AS total_math_graduates
FROM [Math Graduates].dbo.math_graduates
WHERE DEGFIELD = 'Mathematics and Statistics' AND AGE BETWEEN 25 AND 65 AND EMPSTAT = 'Employed' AND PERWT IS NOT NULL
GROUP BY OCC
ORDER BY total_math_graduates DESC;

-- Median wage by major/degree field
WITH wage_data AS (
	SELECT DEGFIELD, INCWAGE, PERWT
	FROM [Math Graduates].dbo.math_graduates
	WHERE AGE BETWEEN 25 AND 65 AND EMPSTAT = 'Employed' AND INCWAGE > 0 AND INCWAGE IS NOT NULL AND PERWT IS NOT NULL
),
weighted_wages AS (
	SELECT DEGFIELD, INCWAGE, PERWT, SUM(PERWT) OVER (PARTITION BY DEGFIELD ORDER BY INCWAGE ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS cumulative_weight, SUM(PERWT) OVER (PARTITION BY DEGFIELD) / 2.0 AS cutoff
	FROM wage_data
),
median_rows AS (
    SELECT
        DEGFIELD,
        INCWAGE,
        ROW_NUMBER() OVER (
            PARTITION BY DEGFIELD
            ORDER BY INCWAGE
        ) AS rn
    FROM weighted_wages
    WHERE cumulative_weight >= cutoff
)
SELECT
    DEGFIELD,
    INCWAGE AS weighted_median_wage
FROM median_rows
WHERE rn = 1
ORDER BY weighted_median_wage DESC;

-- Math graduates by industry
SELECT IND, SUM(PERWT) AS total_math_graduates
FROM [Math Graduates].dbo.math_graduates
WHERE DEGFIELD = 'Mathematics and Statistics' AND AGE BETWEEN 25 AND 65 AND EMPSTAT = 'Employed' AND PERWT IS NOT NULL
GROUP BY IND
ORDER BY total_math_graduates DESC;

-- Median wage by occupation for math graduates
WITH wage_data AS (
    SELECT 
        OCC, 
        INCWAGE, 
        PERWT
    FROM [Math Graduates].dbo.math_graduates
    WHERE DEGFIELD = 'Mathematics and Statistics'
      AND AGE BETWEEN 25 AND 65
      AND EMPSTAT = 'Employed'
      AND INCWAGE > 0
      AND INCWAGE IS NOT NULL
      AND PERWT IS NOT NULL
      AND OCC IS NOT NULL
),
weighted_wages AS (
    SELECT 
        OCC,
        INCWAGE,
        PERWT,
        SUM(PERWT) OVER (
            PARTITION BY OCC 
            ORDER BY INCWAGE 
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS cumulative_weight,
        SUM(PERWT) OVER (
            PARTITION BY OCC
        ) / 2.0 AS cutoff
    FROM wage_data
),
median_rows AS (
    SELECT
        OCC,
        INCWAGE,
        ROW_NUMBER() OVER (
            PARTITION BY OCC
            ORDER BY INCWAGE
        ) AS rn
    FROM weighted_wages
    WHERE cumulative_weight >= cutoff
)
SELECT
    OCC,
    INCWAGE AS weighted_median_wage
FROM median_rows
WHERE rn = 1
ORDER BY weighted_median_wage DESC;

-- Median wage by degree level/educational attainment for math graduates
WITH wage_data AS (
    SELECT 
        EDUCD, 
        INCWAGE, 
        PERWT
    FROM [Math Graduates].dbo.math_graduates
    WHERE DEGFIELD = 'Mathematics and Statistics'
      AND AGE BETWEEN 25 AND 65
      AND EMPSTAT = 'Employed'
      AND INCWAGE > 0
      AND INCWAGE IS NOT NULL
      AND PERWT IS NOT NULL
      AND EDUCD IS NOT NULL
),
weighted_wages AS (
    SELECT 
        EDUCD,
        INCWAGE,
        PERWT,
        SUM(PERWT) OVER (
            PARTITION BY EDUCD 
            ORDER BY INCWAGE 
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS cumulative_weight,
        SUM(PERWT) OVER (
            PARTITION BY EDUCD
        ) / 2.0 AS cutoff
    FROM wage_data
),
median_rows AS (
    SELECT
        EDUCD,
        INCWAGE,
        ROW_NUMBER() OVER (
            PARTITION BY EDUCD
            ORDER BY INCWAGE
        ) AS rn
    FROM weighted_wages
    WHERE cumulative_weight >= cutoff
)
SELECT
    EDUCD,
    INCWAGE AS weighted_median_wage
FROM median_rows
WHERE rn = 1
ORDER BY weighted_median_wage DESC;

-- Median wage by sex for math graduates
WITH wage_data AS (
    SELECT 
        SEX, 
        INCWAGE, 
        PERWT
    FROM [Math Graduates].dbo.math_graduates
    WHERE DEGFIELD = 'Mathematics and Statistics'
      AND AGE BETWEEN 25 AND 65
      AND EMPSTAT = 'Employed'
      AND INCWAGE > 0
      AND INCWAGE IS NOT NULL
      AND PERWT IS NOT NULL
      AND SEX IS NOT NULL
),
weighted_wages AS (
    SELECT 
        SEX,
        INCWAGE,
        PERWT,
        SUM(PERWT) OVER (
            PARTITION BY SEX 
            ORDER BY INCWAGE 
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS cumulative_weight,
        SUM(PERWT) OVER (
            PARTITION BY SEX
        ) / 2.0 AS cutoff
    FROM wage_data
),
median_rows AS (
    SELECT
        SEX,
        INCWAGE,
        ROW_NUMBER() OVER (
            PARTITION BY SEX
            ORDER BY INCWAGE
        ) AS rn
    FROM weighted_wages
    WHERE cumulative_weight >= cutoff
)
SELECT
    SEX,
    INCWAGE AS weighted_median_wage
FROM median_rows
WHERE rn = 1
ORDER BY weighted_median_wage DESC;

-- Median wage by race for math graduates
WITH wage_data AS (
    SELECT 
        RACE, 
        INCWAGE, 
        PERWT
    FROM [Math Graduates].dbo.math_graduates
    WHERE DEGFIELD = 'Mathematics and Statistics'
      AND AGE BETWEEN 25 AND 65
      AND EMPSTAT = 'Employed'
      AND INCWAGE > 0
      AND INCWAGE IS NOT NULL
      AND PERWT IS NOT NULL
      AND RACE IS NOT NULL
),
weighted_wages AS (
    SELECT 
        RACE,
        INCWAGE,
        PERWT,
        SUM(PERWT) OVER (
            PARTITION BY RACE 
            ORDER BY INCWAGE 
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS cumulative_weight,
        SUM(PERWT) OVER (
            PARTITION BY RACE
        ) / 2.0 AS cutoff
    FROM wage_data
),
median_rows AS (
    SELECT
        RACE,
        INCWAGE,
        ROW_NUMBER() OVER (
            PARTITION BY RACE
            ORDER BY INCWAGE
        ) AS rn
    FROM weighted_wages
    WHERE cumulative_weight >= cutoff
)
SELECT
    RACE,
    INCWAGE AS weighted_median_wage
FROM median_rows
WHERE rn = 1
ORDER BY weighted_median_wage DESC;

-- Unemployment rate by sex for math graduates
WITH labor_force AS (
    SELECT 
        SEX,
        EMPSTAT, 
        PERWT
    FROM [Math Graduates].dbo.math_graduates
    WHERE DEGFIELD = 'Mathematics and Statistics'
      AND AGE BETWEEN 25 AND 65
      AND EMPSTAT IN ('Employed', 'Unemployed')
      AND PERWT IS NOT NULL
      AND SEX IS NOT NULL
)
SELECT 
    SEX,
    SUM(CASE 
            WHEN EMPSTAT = 'Unemployed' 
            THEN PERWT 
            ELSE 0 
        END) AS unemployed,
    SUM(PERWT) AS labor_force,
    SUM(CASE 
            WHEN EMPSTAT = 'Unemployed' 
            THEN PERWT 
            ELSE 0 
        END) * 100.0 / NULLIF(SUM(PERWT), 0) AS unemployment_rate
FROM labor_force
GROUP BY SEX
ORDER BY unemployment_rate DESC;