# Medicare Outpatient Hospital Spending in Tennessee — 2020 SQL Analysis

## Executive summary 

**Bottom line:** Tennessee's 2020 Medicare outpatient spending is highly concentrated — a handful of procedures and a handful of hospitals account for most of it, and metro hospitals are paid far more per service than rural ones.

- **Question:** Where does Medicare outpatient hospital spending go in Tennessee, and how does payment intensity differ across procedures, hospitals, and rural/urban location?
- **What we did:** Aggregated 2,724 hospital-by-procedure records from the public CMS outpatient file into procedure-level and hospital-level totals, then compared metropolitan, micropolitan, and rural hospitals.
- **What we found:** The top 5 of 65 procedure codes account for about 44% of estimated outpatient payments (≈$190M of ≈$430M), and the top 5 of 84 hospitals for about 34%. Medicare pays roughly 13 cents per dollar of submitted charges. Metropolitan hospitals account for ≈89% of estimated payments and average ≈2.3× the payment per service of rural hospitals.
- **What it means:** Cost-management and contracting attention can focus on a small set of high-volume procedures and large metro systems. The rural gap likely reflects service mix and volume as much as unit price.
- **Confidence and caveats:** Descriptive analysis of FFS Medicare only, one state, one year; totals are estimated as average payment × services. Not causal.

## Business question
Where is Medicare outpatient hospital spending concentrated in Tennessee, and how does payment intensity vary across procedure types, hospitals, and rural/urban geography?

## Data
- **Source:** CMS "Medicare Outpatient Hospitals — by Provider and Service" (data.cms.gov), 2020 file
- **Filter:** Tennessee only (`Rndrng_Prvdr_State_Abrvtn = 'TN'`)
- **Size:** 2,724 rows × 18 columns; 84 hospitals; 65 APC codes
- **Grain:** One row per hospital × APC code
- **Metric note:** The file does not include total payment or total charges. Estimated totals are derived as `Avg_Mdcr_Pymt_Amt × CAPC_Srvcs` (average Medicare payment per service × number of services) and similarly for submitted charges.

## Method
- CSV loaded into SQLite (`data/claims.db`, table `outpatient_hospitals`) via `python/01_load_to_sqlite.py`
- 7 analytical SQL queries in `sql/analysis_queries.sql` (aggregation, ranking, window function, CASE-based grouping, outlier share)
- Results exported to `outputs/tables/q1.csv` … `q7.csv` by `python/02_run_queries.py`

## Key findings

1. **Spending is highly concentrated at the procedure level.** The top 5 APC codes account for ≈$190M of the ≈$430M estimated total Medicare outpatient payment (≈44%). Level 5 Musculoskeletal Procedures alone account for ≈$62.5M (14.5%), followed by Comprehensive Observation Services (≈$39.4M, 9.2%).

2. **Spending is also concentrated at the hospital level.** The top 5 of 84 hospitals account for ≈$148M (≈34% of total estimated payments). Vanderbilt University Medical Center is the largest single provider (≈$39.3M, 9.1%).

3. **Medicare pays a small fraction of submitted charges.** Across all 2,724 provider-APC rows, estimated total submitted charges are ≈$3.36B vs. ≈$430M in estimated Medicare payments — about 12.8 cents paid per dollar billed.

4. **Metropolitan hospitals dominate both volume and payment intensity.** 43 metropolitan hospitals account for ≈$383M (≈89%) of estimated payments, with an average payment per service of ≈$4,437 — about 2.3× the rural average (≈$1,918). Micropolitan hospitals sit in between (≈$2,998).

5. **Outlier-service use is concentrated in a few procedure codes.** The top outlier-share APCs are Level 4 Extraocular/Plastic Eye Procedures (≈18.8% of services flagged as outliers) and Level 5 ENT Procedures (≈18.6%).

## Figures

![Top 5 APC codes](outputs/figures/top5_apc.png)
![Urban vs rural](outputs/figures/urban_rural.png)

## How to run
```
pip install -r requirements.txt
python3 python/01_load_to_sqlite.py
python3 python/02_run_queries.py
```

## Files
- `data/raw/` — raw CMS CSV (TN, 2020)
- `sql/analysis_queries.sql` — 7 analytical queries
- `python/01_load_to_sqlite.py` — loads CSV into SQLite
- `python/02_run_queries.py` — runs queries, exports CSVs
- `outputs/tables/` — query outputs (q1.csv … q7.csv)

## Limitations
- 2020 only; no year-over-year trend. A 2019 or 2021 file would enable trend analysis.
- `Avg_Mdcr_Pymt_Amt × CAPC_Srvcs` is an approximation of total payment; actual total payment may differ slightly due to rounding, outlier adjustments, and beneficiary-level variation.
- RUCA-based rural/urban grouping (Q6) covers 1,482 of 2,724 rows — rows with missing RUCA or missing payment are excluded.
- Q4 reports **Medicare-allowed** amount per dollar of submitted charges (not actual payment), per hospital; Q1 reports **actual payment** per dollar of submitted charges, weighted by service volume. They answer slightly different questions.
- FFS Medicare only; excludes Medicare Advantage.
- Descriptive analysis; no causal claims.
