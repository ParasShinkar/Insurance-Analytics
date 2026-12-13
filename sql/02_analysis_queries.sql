-- Insurance analytics: data checks and analysis queries (SQL Server / T-SQL)
-- Assumes table [dbo].[InsuranceData] was created by importing data/insurance_data.csv
-- into the Insurancedb database (see 01_database_setup_and_sample_query.sql).
USE Insurancedb;
GO

-- 1. Data quality: row count vs distinct policies, and the duplicated policy numbers
SELECT COUNT(*) AS total_rows,
       COUNT(DISTINCT PolicyNumber) AS distinct_policies
FROM dbo.InsuranceData;

SELECT PolicyNumber, COUNT(*) AS copies
FROM dbo.InsuranceData
GROUP BY PolicyNumber
HAVING COUNT(*) > 1;

-- 2. Remove exact duplicate rows into a clean table (keeps one row per policy)
WITH ranked AS (
    SELECT *, ROW_NUMBER() OVER (PARTITION BY PolicyNumber ORDER BY (SELECT NULL)) AS rn
    FROM dbo.InsuranceData
)
SELECT PolicyNumber, CustomerID, Gender, Age, PolicyType, PolicyStartDate, PolicyEndDate,
       PremiumAmount, CoverageAmount, ClaimNumber, ClaimDate, ClaimAmount, ClaimStatus
INTO dbo.InsuranceData_Clean
FROM ranked
WHERE rn = 1;

-- 3. Totals on the clean table
SELECT COUNT(*) AS policies,
       SUM(PremiumAmount)  AS total_premium,
       SUM(CoverageAmount) AS total_coverage,
       SUM(ClaimAmount)    AS total_claim_amount
FROM dbo.InsuranceData_Clean;

-- 4. Policies and premium by policy type
SELECT PolicyType,
       COUNT(*)                         AS policies,
       ROUND(AVG(PremiumAmount), 2)     AS avg_premium,
       ROUND(SUM(PremiumAmount), 2)     AS total_premium
FROM dbo.InsuranceData_Clean
GROUP BY PolicyType
ORDER BY policies DESC;

-- 5. Claim status mix by policy type (% of policies)
SELECT PolicyType,
       ROUND(100.0 * SUM(CASE WHEN ClaimStatus = 'Settled'  THEN 1 ELSE 0 END) / COUNT(*), 1) AS settled_pct,
       ROUND(100.0 * SUM(CASE WHEN ClaimStatus = 'Pending'  THEN 1 ELSE 0 END) / COUNT(*), 1) AS pending_pct,
       ROUND(100.0 * SUM(CASE WHEN ClaimStatus = 'Rejected' THEN 1 ELSE 0 END) / COUNT(*), 1) AS rejected_pct
FROM dbo.InsuranceData_Clean
GROUP BY PolicyType
ORDER BY PolicyType;

-- 6. Settled claim amount compared with premium, by policy type
SELECT PolicyType,
       ROUND(SUM(PremiumAmount), 2) AS total_premium,
       ROUND(SUM(CASE WHEN ClaimStatus = 'Settled' THEN ClaimAmount ELSE 0 END), 2) AS settled_claims,
       ROUND(100.0 * SUM(CASE WHEN ClaimStatus = 'Settled' THEN ClaimAmount ELSE 0 END)
             / SUM(PremiumAmount), 1) AS settled_to_premium_pct
FROM dbo.InsuranceData_Clean
GROUP BY PolicyType
ORDER BY settled_to_premium_pct DESC;

-- 7. Claim behaviour by age group
SELECT CASE WHEN Age <= 30 THEN '18-30'
            WHEN Age <= 45 THEN '31-45'
            WHEN Age <= 60 THEN '46-60'
            ELSE '61+' END AS age_group,
       COUNT(*)                     AS policies,
       ROUND(AVG(ClaimAmount), 2)   AS avg_claim_amount
FROM dbo.InsuranceData_Clean
GROUP BY CASE WHEN Age <= 30 THEN '18-30'
              WHEN Age <= 45 THEN '31-45'
              WHEN Age <= 60 THEN '46-60'
              ELSE '61+' END
ORDER BY age_group;
