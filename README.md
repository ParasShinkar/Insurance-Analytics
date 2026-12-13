# Insurance Analytics (SQL Server + Power BI)

A policy and claims analysis of 10,000 insurance policies across five policy types. SQL is used for data checks, de-duplication and analysis queries, and Power BI is used for the dashboard.

> **Course context:** the Power BI dashboard was built while following a course. <!-- Edit: add what you did yourself. -->

## Business question
How do premiums, coverage and claims differ by policy type and customer age group, and how are claims distributed across Settled, Pending and Rejected?

## Data
- **File:** `data/insurance_data.csv`, 10,004 rows and 13 columns.
- **Columns:** PolicyNumber, CustomerID, Gender, Age, PolicyType, PolicyStartDate, PolicyEndDate, PremiumAmount, CoverageAmount, ClaimNumber, ClaimDate, ClaimAmount, ClaimStatus.
- **Policy types:** Travel, Health, Auto, Life, Home. Customer ages 18 to 87. Dates are `DD-MM-YYYY`; policies start between Jul 2023 and Jul 2024.
- **Source and licence:** not confirmed. Verify before relying on this repo for redistribution. The data looks like sample/synthetic data (see Limitations).

## Data quality findings
- **Duplicates:** 10,004 rows but only 10,000 distinct policy numbers. Four rows are exact duplicates (policies P1, P4 and two extra copies of P2).
- **Impact:** any total that sums the raw table counts those rows more than once. The SQL below creates a de-duplicated table (`InsuranceData_Clean`). If your Power BI report loads the raw CSV, apply the same de-duplication in Power Query so totals match.
- **Claims:** every `Rejected` row has a zero claim amount and no claim date, while every `Settled` or `Pending` row has both. No claim dates fall outside the policy period.

## SQL
`sql/01_database_setup_and_sample_query.sql` creates the database. `sql/02_analysis_queries.sql` contains:
1. Row count vs distinct policies, and the duplicated policy numbers
2. A de-duplicated table using `ROW_NUMBER() OVER (PARTITION BY ...)`
3. Totals on the clean table
4. Policies and premium by policy type
5. Claim status mix by policy type
6. Settled claims compared with premium, by policy type
7. Claim amount by age group (using `CASE` bands)

## Power BI dashboard
**Page 1:** cards for total premium, coverage and claim amount; Count of Active/Inactive policies; No. of Claim Status; Premium Amount by Policy Type; a matrix of claim status, coverage and policy type; claim amount by age group; slicers for policy number, claim number and customer ID.
**Page 2:** a detail table with all policy fields.

## Results (de-duplicated data, computed from the CSV)
| Metric | Value |
|---|---|
| Policies | 10,000 |
| Total premium | 5,974,060.08 |
| Total coverage | 600,331,176.46 |
| Total claim amount | 16,904,295.27 |
| Claim status | Rejected 4,354, Settled 3,386, Pending 2,260 |

| Policy type | Policies | Avg premium | Rejected share* |
|---|---|---|---|
| Travel | 4,145 | 597.26 | 42.9% |
| Health | 2,000 | 599.86 | 43.4% |
| Auto | 1,594 | 602.02 | 42.2% |
| Life | 1,248 | 588.79 | 45.4% |
| Home | 1,013 | 596.48 | 46.2% |

*Share of policies with status Rejected.

Average premium is close to 600 for every policy type, and claim status shares are similar across types (rejected 42% to 46%), so policy type explains little in this dataset.

## Limitations
- Settled claims alone add up to about 169% of total premium. A real insurer could not run at that level, so this dataset is most likely synthetic. Treat the results as a demonstration of method.
- It's unclear whether a "Rejected" row is a rejected claim or a policy with no claim, because rejected rows carry no amount or date.
- The SQL queries are written for SQL Server. Run them and compare against the table above.

## Repository structure
```
data/        insurance_data.csv
sql/         database setup + analysis queries
power-bi/    Power BI report (.pbix)
```

## Author
Paras Shinkar
