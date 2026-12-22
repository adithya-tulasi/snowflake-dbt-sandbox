# Pharma Rx Claims Lakehouse: Snowflake, Snowpark Python & dbt

Production-grade end-to-end data engineering reference pipeline built on **Snowflake**, **Snowpark Python**, **dbt**, and **Apache Airflow**.

## Architecture

```text
Raw Semi-Structured JSON (VARIANT)
       │
       ▼  [Snowflake Append-Only Stream: bronze.s_raw_claims]
Snowpark Python Stored Procedure (silver.sp_process_claims_snowpark)
  • Lazy SQL pushdown (0 data pulled to Python driver)
  • LATERAL FLATTEN on diagnosis_codes[] + Window ROW_NUMBER() deduplication
  • Idempotent Table.merge() with EQUAL_NULL() composite keys
       │
       ▼  [Silver Layer: silver.stg_claims]
dbt Analytics Engineering Layer (pharma_dbt)
  • Staging View (stg_rx_claims) + Source Freshness SLA monitoring
  • SCD Type 2 Snapshot (snp_drugs) with invalidate_hard_deletes=True
  • Incremental Gold Fact (fct_claims) with unique_key, incremental_predicates
    (7-day micro-partition pruning), on_schema_change='fail', and CLUSTER BY
  • Enforced Model Contracts (contract: {enforced: true}) + Generic & Singular Tests
```

## Key Engineering Highlights
- **Zero-Copy & Cost Governance:** Isolated `LOADER_ROLE`, `TRANSFORMER_ROLE`, and `ANALYST_ROLE` RBAC, auto-suspending `COMPUTE_WH` (`60s`), Zero-Copy Cloning (`CLONE`), and Time Travel.
- **Micro-Partition Pruning in Incremental Merges:** Uses `incremental_predicates` on `fill_date` alongside `CLUSTER BY (fill_date, drug_code)` to avoid full-table scans during `MERGE INTO`.
- **Enforced Data Contracts:** Validates exact Snowflake column types (`varchar`, `number(10,2)`, `date`, `timestamp_ntz`) and blocks breaking schema drift at runtime.
