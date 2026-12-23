-- Q1: Overall summary of Tennessee outpatient hospital spending (2020)
SELECT
    COUNT(*) AS n_rows,
    COUNT(DISTINCT Rndrng_Prvdr_CCN) AS n_hospitals,
    COUNT(DISTINCT APC_Cd) AS n_apc_codes,
    SUM(Bene_Cnt) AS total_beneficiaries,
    SUM(CAPC_Srvcs) AS total_services,
    ROUND(SUM(Avg_Mdcr_Pymt_Amt * CAPC_Srvcs), 0) AS est_total_medicare_payment,
    ROUND(SUM(Avg_Tot_Sbmtd_Chrgs * CAPC_Srvcs), 0) AS est_total_submitted_charges
FROM outpatient_hospitals;

-- Q2: Top 10 APC codes by estimated total Medicare payment
SELECT
    APC_Cd,
    APC_Desc,
    COUNT(DISTINCT Rndrng_Prvdr_CCN) AS n_hospitals,
    SUM(Bene_Cnt) AS total_beneficiaries,
    SUM(CAPC_Srvcs) AS total_services,
    ROUND(SUM(Avg_Mdcr_Pymt_Amt * CAPC_Srvcs), 0) AS est_total_medicare_payment,
    ROUND(AVG(Avg_Mdcr_Pymt_Amt), 2) AS avg_payment_per_service
FROM outpatient_hospitals
WHERE Avg_Mdcr_Pymt_Amt IS NOT NULL
GROUP BY APC_Cd, APC_Desc
ORDER BY est_total_medicare_payment DESC
LIMIT 10;

-- Q3: Top 10 hospitals by estimated total Medicare payment
SELECT
    Rndrng_Prvdr_Org_Name AS hospital,
    Rndrng_Prvdr_City AS city,
    SUM(CAPC_Srvcs) AS total_services,
    COUNT(DISTINCT APC_Cd) AS n_apc_codes,
    ROUND(SUM(Avg_Mdcr_Pymt_Amt * CAPC_Srvcs), 0) AS est_total_medicare_payment
FROM outpatient_hospitals
WHERE Avg_Mdcr_Pymt_Amt IS NOT NULL
GROUP BY Rndrng_Prvdr_Org_Name, Rndrng_Prvdr_City
ORDER BY est_total_medicare_payment DESC
LIMIT 10;

-- Q4: Payment-to-charge ratio (markup) by hospital — top 10 highest markup
SELECT
    Rndrng_Prvdr_Org_Name AS hospital,
    Rndrng_Prvdr_City AS city,
    ROUND(AVG(Avg_Tot_Sbmtd_Chrgs), 2) AS avg_submitted_charge,
    ROUND(AVG(Avg_Mdcr_Alowd_Amt), 2) AS avg_medicare_allowed,
    ROUND(AVG(Avg_Mdcr_Alowd_Amt) / NULLIF(AVG(Avg_Tot_Sbmtd_Chrgs), 0), 3) AS payment_to_charge_ratio
FROM outpatient_hospitals
WHERE Avg_Tot_Sbmtd_Chrgs > 0
GROUP BY Rndrng_Prvdr_Org_Name, Rndrng_Prvdr_City
HAVING COUNT(*) >= 5
ORDER BY payment_to_charge_ratio DESC
LIMIT 10;

-- Q5: Window function — top 3 APC codes by estimated payment within each city
SELECT *
FROM (
    SELECT
        Rndrng_Prvdr_City AS city,
        APC_Cd,
        APC_Desc,
        ROUND(SUM(Avg_Mdcr_Pymt_Amt * CAPC_Srvcs), 0) AS est_total_medicare_payment,
        RANK() OVER (
            PARTITION BY Rndrng_Prvdr_City
            ORDER BY SUM(Avg_Mdcr_Pymt_Amt * CAPC_Srvcs) DESC
        ) AS rk
    FROM outpatient_hospitals
    WHERE Avg_Mdcr_Pymt_Amt IS NOT NULL
    GROUP BY Rndrng_Prvdr_City, APC_Cd, APC_Desc
)
WHERE rk <= 3
ORDER BY city, rk;

-- Q6: Rural vs urban comparison (RUCA)
SELECT
    CASE
        WHEN CAST(Rndrng_Prvdr_RUCA AS REAL) < 4 THEN 'Metropolitan'
        WHEN CAST(Rndrng_Prvdr_RUCA AS REAL) < 7 THEN 'Micropolitan'
        ELSE 'Small town / rural'
    END AS area_type,
    COUNT(DISTINCT Rndrng_Prvdr_CCN) AS n_hospitals,
    COUNT(*) AS n_rows,
    ROUND(AVG(Avg_Mdcr_Pymt_Amt), 2) AS avg_payment_per_service,
    ROUND(SUM(Avg_Mdcr_Pymt_Amt * CAPC_Srvcs), 0) AS est_total_medicare_payment
FROM outpatient_hospitals
WHERE Rndrng_Prvdr_RUCA IS NOT NULL
  AND Avg_Mdcr_Pymt_Amt IS NOT NULL
GROUP BY area_type
ORDER BY est_total_medicare_payment DESC;

-- Q7: Outlier services share by APC (top 10 APCs with highest outlier share)
SELECT
    APC_Cd,
    APC_Desc,
    SUM(CAPC_Srvcs) AS total_services,
    SUM(COALESCE(Outlier_Srvcs, 0)) AS total_outlier_services,
    ROUND(
        SUM(COALESCE(Outlier_Srvcs, 0)) / NULLIF(SUM(CAPC_Srvcs), 0),
        4
    ) AS outlier_share
FROM outpatient_hospitals
GROUP BY APC_Cd, APC_Desc
HAVING SUM(CAPC_Srvcs) >= 100
ORDER BY outlier_share DESC
LIMIT 10;