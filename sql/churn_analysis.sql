-- ==========================================================
-- TELECOM CUSTOMER CHURN ANALYSIS - FULL SQL SCRIPT
-- Source table  : telecom_churn_raw
-- Cleaned table : telecom_churn_clean
-- Database      : PostgreSQL
-- Author        : Likhith Yedida.
-- ==========================================================


/************************************************************
0. BASIC DATA CHECKS
************************************************************/

-- 0.1 Row count
SELECT COUNT(*) AS total_rows
FROM telecom_churn_raw;

-- 0.2 Sample rows
SELECT *
FROM telecom_churn_raw
LIMIT 10;

-- 0.3 Churn distribution (raw table)
SELECT 
    churn,
    COUNT(*) AS count_customers
FROM telecom_churn_raw
GROUP BY churn
ORDER BY churn;


/************************************************************
1. DATA QUALITY CHECKS & CLEANING
************************************************************/

-- 1.1 Check NULLs in important columns
SELECT 
    SUM(CASE WHEN gender          IS NULL THEN 1 ELSE 0 END) AS null_gender,
    SUM(CASE WHEN seniorcitizen   IS NULL THEN 1 ELSE 0 END) AS null_seniorcitizen,
    SUM(CASE WHEN tenure          IS NULL THEN 1 ELSE 0 END) AS null_tenure,
    SUM(CASE WHEN monthlycharges  IS NULL THEN 1 ELSE 0 END) AS null_monthlycharges,
    SUM(CASE WHEN totalcharges    IS NULL THEN 1 ELSE 0 END) AS null_totalcharges
FROM telecom_churn_raw;

-- 1.2 Inspect values in TotalCharges that are not numeric (optional)
SELECT DISTINCT totalcharges
FROM telecom_churn_raw
WHERE TRIM(totalcharges) = ''
   OR totalcharges IS NULL;

-- 1.3 (Optional) Convert blank strings to NULL in TotalCharges
--     If you imported as text and blanks exist.
UPDATE telecom_churn_raw
SET totalcharges = NULL
WHERE TRIM(totalcharges) = '';

-- 1.4 Convert TotalCharges from text to numeric safely
ALTER TABLE telecom_churn_raw 
ALTER COLUMN totalcharges TYPE numeric
USING NULLIF(TRIM(totalcharges), '')::numeric;


/************************************************************
2. FEATURE ENGINEERING & CLEAN TABLE
************************************************************/

-- 2.1 Create a cleaned & enriched table
DROP TABLE IF EXISTS telecom_churn_clean;

CREATE TABLE telecom_churn_clean AS
SELECT 
    *,
    -- Tenure buckets / lifecycle segments
    CASE 
        WHEN tenure <= 12 THEN '0–1 year'
        WHEN tenure <= 24 THEN '1–2 years'
        WHEN tenure <= 48 THEN '2–4 years'
        ELSE '4+ years'
    END AS tenure_group,

    -- Monthly charge segments / price tiers
    CASE
        WHEN monthlycharges < 40 THEN 'Low'
        WHEN monthlycharges < 80 THEN 'Medium'
        ELSE 'High'
    END AS charge_segment
FROM telecom_churn_raw;


/************************************************************
3. VALIDATION OF ENGINEERED FEATURES
************************************************************/

-- 3.1 Check sample of clean table
SELECT *
FROM telecom_churn_clean
LIMIT 10;

-- 3.2 Validate tenure_group distribution
SELECT 
    tenure_group,
    COUNT(*) AS customers
FROM telecom_churn_clean
GROUP BY tenure_group
ORDER BY tenure_group;

-- 3.3 Validate charge_segment distribution
SELECT 
    charge_segment,
    COUNT(*) AS customers
FROM telecom_churn_clean
GROUP BY charge_segment
ORDER BY charge_segment;


/************************************************************
4. EXPLORATORY DATA ANALYSIS (EDA)
************************************************************/

---------------------------
-- 4.1 Overall churn rate
---------------------------
SELECT 
    COUNT(*) AS total_customers,
    SUM(CASE WHEN churn = 'Yes' THEN 1 ELSE 0 END) AS churned_customers,
    ROUND(
        SUM(CASE WHEN churn = 'Yes' THEN 1 ELSE 0 END)::numeric 
        / COUNT(*) * 100,
        2
    ) AS churn_rate_percentage
FROM telecom_churn_clean;


-----------------------------------
-- 4.2 Churn by contract type
-----------------------------------
SELECT 
    contract,
    COUNT(*) AS total,
    SUM(CASE WHEN churn = 'Yes' THEN 1 ELSE 0 END) AS churned,
    ROUND(
        SUM(CASE WHEN churn = 'Yes' THEN 1 ELSE 0 END)::numeric 
        / COUNT(*) * 100,
        2
    ) AS churn_rate
FROM telecom_churn_clean
GROUP BY contract
ORDER BY churn_rate DESC;


-----------------------------------
-- 4.3 Churn by tenure group
-----------------------------------
SELECT 
    tenure_group,
    COUNT(*) AS total,
    SUM(CASE WHEN churn = 'Yes' THEN 1 ELSE 0 END) AS churned,
    ROUND(
        SUM(CASE WHEN churn = 'Yes' THEN 1 ELSE 0 END)::numeric 
        / COUNT(*) * 100,
        2
    ) AS churn_rate
FROM telecom_churn_clean
GROUP BY tenure_group
ORDER BY churn_rate DESC;


----------------------------------------------
-- 4.4 Churn by price tier (charge_segment)
----------------------------------------------
SELECT 
    charge_segment,
    COUNT(*) AS total,
    SUM(CASE WHEN churn = 'Yes' THEN 1 ELSE 0 END) AS churned,
    ROUND(
        SUM(CASE WHEN churn = 'Yes' THEN 1 ELSE 0 END)::numeric 
        / COUNT(*) * 100,
        2
    ) AS churn_rate
FROM telecom_churn_clean
GROUP BY charge_segment
ORDER BY churn_rate DESC;


-----------------------------------
-- 4.5 Demographic analysis
-----------------------------------

-- 4.5.1 Churn by gender
SELECT 
    gender,
    COUNT(*) AS total,
    SUM(CASE WHEN churn = 'Yes' THEN 1 ELSE 0 END) AS churned,
    ROUND(
        SUM(CASE WHEN churn = 'Yes' THEN 1 ELSE 0 END)::numeric 
        / COUNT(*) * 100,
        2
    ) AS churn_rate
FROM telecom_churn_clean
GROUP BY gender
ORDER BY churn_rate DESC;

-- 4.5.2 Churn by senior citizen
SELECT 
    seniorcitizen,
    COUNT(*) AS total,
    SUM(CASE WHEN churn = 'Yes' THEN 1 ELSE 0 END) AS churned,
    ROUND(
        SUM(CASE WHEN churn = 'Yes' THEN 1 ELSE 0 END)::numeric 
        / COUNT(*) * 100,
        2
    ) AS churn_rate
FROM telecom_churn_clean
GROUP BY seniorcitizen
ORDER BY churn_rate DESC;

-- 4.5.3 Churn by partner status
SELECT 
    partner,
    COUNT(*) AS total,
    SUM(CASE WHEN churn = 'Yes' THEN 1 ELSE 0 END) AS churned,
    ROUND(
        SUM(CASE WHEN churn = 'Yes' THEN 1 ELSE 0 END)::numeric 
        / COUNT(*) * 100,
        2
    ) AS churn_rate
FROM telecom_churn_clean
GROUP BY partner
ORDER BY churn_rate DESC;

-- 4.5.4 Churn by dependents
SELECT 
    dependents,
    COUNT(*) AS total,
    SUM(CASE WHEN churn = 'Yes' THEN 1 ELSE 0 END) AS churned,
    ROUND(
        SUM(CASE WHEN churn = 'Yes' THEN 1 ELSE 0 END)::numeric 
        / COUNT(*) * 100,
        2
    ) AS churn_rate
FROM telecom_churn_clean
GROUP BY dependents
ORDER BY churn_rate DESC;


-----------------------------------
-- 4.6 Service usage features
-----------------------------------

-- 4.6.1 Churn by internet service type
SELECT 
    internetservice,
    COUNT(*) AS total,
    SUM(CASE WHEN churn = 'Yes' THEN 1 ELSE 0 END) AS churned,
    ROUND(
        SUM(CASE WHEN churn = 'Yes' THEN 1 ELSE 0 END)::numeric 
        / COUNT(*) * 100,
        2
    ) AS churn_rate
FROM telecom_churn_clean
GROUP BY internetservice
ORDER BY churn_rate DESC;

-- 4.6.2 Churn by tech support
SELECT 
    techsupport,
    COUNT(*) AS total,
    SUM(CASE WHEN churn = 'Yes' THEN 1 ELSE 0 END) AS churned,
    ROUND(
        SUM(CASE WHEN churn = 'Yes' THEN 1 ELSE 0 END)::numeric 
        / COUNT(*) * 100,
        2
    ) AS churn_rate
FROM telecom_churn_clean
GROUP BY techsupport
ORDER BY churn_rate DESC;

-- 4.6.3 Churn by online security
SELECT 
    onlinesecurity,
    COUNT(*) AS total,
    SUM(CASE WHEN churn = 'Yes' THEN 1 ELSE 0 END) AS churned,
    ROUND(
        SUM(CASE WHEN churn = 'Yes' THEN 1 ELSE 0 END)::numeric 
        / COUNT(*) * 100,
        2
    ) AS churn_rate
FROM telecom_churn_clean
GROUP BY onlinesecurity
ORDER BY churn_rate DESC;

-- 4.6.4 Churn by online backup
SELECT 
    onlinebackup,
    COUNT(*) AS total,
    SUM(CASE WHEN churn = 'Yes' THEN 1 ELSE 0 END) AS churned,
    ROUND(
        SUM(CASE WHEN churn = 'Yes' THEN 1 ELSE 0 END)::numeric 
        / COUNT(*) * 100,
        2
    ) AS churn_rate
FROM telecom_churn_clean
GROUP BY onlinebackup
ORDER BY churn_rate DESC;

-- 4.6.5 Churn by device protection
SELECT 
    deviceprotection,
    COUNT(*) AS total,
    SUM(CASE WHEN churn = 'Yes' THEN 1 ELSE 0 END) AS churned,
    ROUND(
        SUM(CASE WHEN churn = 'Yes' THEN 1 ELSE 0 END)::numeric 
        / COUNT(*) * 100,
        2
    ) AS churn_rate
FROM telecom_churn_clean
GROUP BY deviceprotection
ORDER BY churn_rate DESC;


-----------------------------------
-- 4.7 Billing & payment features
-----------------------------------

-- 4.7.1 Churn by payment method
SELECT 
    paymentmethod,
    COUNT(*) AS total,
    SUM(CASE WHEN churn = 'Yes' THEN 1 ELSE 0 END) AS churned,
    ROUND(
        SUM(CASE WHEN churn = 'Yes' THEN 1 ELSE 0 END)::numeric 
        / COUNT(*) * 100,
        2
    ) AS churn_rate
FROM telecom_churn_clean
GROUP BY paymentmethod
ORDER BY churn_rate DESC;

-- 4.7.2 Churn by paperless billing
SELECT 
    paperlessbilling,
    COUNT(*) AS total,
    SUM(CASE WHEN churn = 'Yes' THEN 1 ELSE 0 END) AS churned,
    ROUND(
        SUM(CASE WHEN churn = 'Yes' THEN 1 ELSE 0 END)::numeric 
        / COUNT(*) * 100,
        2
    ) AS churn_rate
FROM telecom_churn_clean
GROUP BY paperlessbilling
ORDER BY churn_rate DESC;


/************************************************************
5. HIGH-RISK CUSTOMER SEGMENTATION
************************************************************/

-- 5.1 High-risk segment:
--     Month-to-month, high charges, new customers (0–1 year)
SELECT
    customerid,
    tenure,
    monthlycharges,
    contract,
    internetservice,
    charge_segment,
    tenure_group,
    churn
FROM telecom_churn_clean
WHERE 
    contract = 'Month-to-month'
    AND charge_segment = 'High'
    AND tenure_group = '0–1 year';


-- ==========================================================
-- END OF SCRIPT
-- ==========================================================
