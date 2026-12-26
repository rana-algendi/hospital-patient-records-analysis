-- Hospital Patient Records - business questions (MySQL 8+)
USE hospital;

-- Q1. Encounters and unique patients by year and month.
-- Rows with month = NULL are yearly totals; year = NULL is the grand total.
-- 2022 is incomplete (Jan-Feb only).
SELECT YEAR(START) AS yr, MONTH(START) AS mon,
       COUNT(*) AS encounters,
       COUNT(DISTINCT PATIENT) AS unique_patients
FROM encounters
GROUP BY YEAR(START), MONTH(START) WITH ROLLUP;





-- Q2. Most common encounter types, with median and average duration (hours).
WITH ranked AS (
    SELECT ENCOUNTERCLASS, DURATION_HOURS,
           ROW_NUMBER() OVER (PARTITION BY ENCOUNTERCLASS ORDER BY DURATION_HOURS) AS rn,
           COUNT(*) OVER (PARTITION BY ENCOUNTERCLASS) AS cnt
    FROM encounters
)
SELECT ENCOUNTERCLASS,
       MAX(cnt) AS encounters,
       ROUND(AVG(CASE WHEN rn IN (FLOOR((cnt + 1) / 2), CEIL((cnt + 1) / 2))
                      THEN DURATION_HOURS END), 2) AS median_hours,
       ROUND(AVG(DURATION_HOURS), 2) AS avg_hours
FROM ranked
GROUP BY ENCOUNTERCLASS
ORDER BY encounters DESC;




-- Q3. Total and average claim cost by encounter type.
SELECT ENCOUNTERCLASS,
       ROUND(SUM(TOTAL_CLAIM_COST), 2) AS total_cost,
       ROUND(AVG(TOTAL_CLAIM_COST), 2) AS avg_cost
FROM encounters
GROUP BY ENCOUNTERCLASS
ORDER BY total_cost DESC;

-- Q4. Top 10 procedures by total base cost.
SELECT CODE, DESCRIPTION,
       COUNT(*) AS times_performed,
       ROUND(SUM(BASE_COST), 2) AS total_base_cost
FROM procedures
GROUP BY CODE, DESCRIPTION
ORDER BY total_base_cost DESC
LIMIT 10;

-- Q5. Coverage and uncovered amount per payer.
SELECT p.NAME AS payer,
       ROUND(SUM(e.TOTAL_CLAIM_COST), 2) AS total_cost,
       ROUND(SUM(e.PAYER_COVERAGE), 2) AS covered,
       ROUND(SUM(e.UNCOVERED_COST), 2) AS uncovered,
       ROUND(100 * SUM(e.PAYER_COVERAGE) / NULLIF(SUM(e.TOTAL_CLAIM_COST), 0), 2) AS coverage_pct
FROM encounters e
JOIN payers p ON p.Id = e.PAYER
GROUP BY p.Id, p.NAME
ORDER BY uncovered DESC;


-- Q6. What percentage of patients are readmitted within 30 days after an inpatient discharge?
-- كام نسبة المرضى اللي رجعوا خلال 30 يوم بعد ما خرجوا من زيارة inpatient؟
WITH inpatient_visits AS (
    SELECT
        e.Id AS encounter_id,
        e.PATIENT AS patient_id,
        e.START AS start_date,
        e.STOP AS stop_date,
        LEAD(e.START) OVER (
            PARTITION BY e.PATIENT
            ORDER BY e.START, e.Id
        ) AS next_visit_start
    FROM encounters e
    WHERE LOWER(e.ENCOUNTERCLASS) = 'inpatient'
      AND e.STOP IS NOT NULL
),
flagged AS (
    SELECT
        encounter_id,
        patient_id,
        CASE
            WHEN next_visit_start IS NOT NULL
             AND DATEDIFF(next_visit_start, stop_date) BETWEEN 0 AND 30
            THEN 1 ELSE 0
        END AS readmitted_30d
    FROM inpatient_visits
)
SELECT
    COUNT(*) AS total_inpatient_discharges,
    SUM(readmitted_30d) AS readmissions_within_30d,
    ROUND(100.0 * SUM(readmitted_30d) / NULLIF(COUNT(*), 0), 2) AS readmission_rate_pct
FROM flagged;




-- Q7. Which age group generates the highest total cost?
-- أنهي فئة عمرية بتعمل أعلى تكلفة؟
SELECT
    CASE
        WHEN age_at_visit < 18 THEN 'Under 18'
        WHEN age_at_visit BETWEEN 18 AND 34 THEN '18-34'
        WHEN age_at_visit BETWEEN 35 AND 49 THEN '35-49'
        WHEN age_at_visit BETWEEN 50 AND 64 THEN '50-64'
        ELSE '65+'
    END AS age_group,
    COUNT(DISTINCT encounter_id) AS total_encounters,
    COUNT(DISTINCT patient_id) AS unique_patients,
    ROUND(SUM(total_claim_cost), 2) AS total_claim_cost,
    ROUND(SUM(uncovered_cost), 2) AS total_uncovered_cost
FROM (
    SELECT
        e.Id AS encounter_id,
        e.PATIENT AS patient_id,
        e.TOTAL_CLAIM_COST AS total_claim_cost,
        (e.TOTAL_CLAIM_COST - e.PAYER_COVERAGE) AS uncovered_cost,
        TIMESTAMPDIFF(YEAR, p.BIRTHDATE, e.START) AS age_at_visit
    FROM encounters e
    JOIN patients p
        ON p.Id = e.PATIENT
    WHERE p.BIRTHDATE IS NOT NULL
      AND e.START IS NOT NULL
) t
GROUP BY age_group
ORDER BY total_claim_cost DESC;