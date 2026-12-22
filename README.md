# Pharma Rx Claims Lakehouse: Snowflake, Snowpark & dbt

End-to-end data engineering reference pipeline built using Snowflake, Snowpark Python, dbt, and Apache Airflow.

## Architecture

```text
Raw JSON Events (VARIANT)
       │
       ▼  [Append-Only Stream: bronze.s_raw_claims]
Snowpark Python Stored Procedure (silver.sp_process_claims_snowpark)
  • Lazy SQL execution inside the Snowflake warehouse
  • Flattens diagnosis arrays + Window ROW_NUMBER() deduplication
  • Idempotent Table.merge() handling NULL composite keys
       │
       ▼  [Silver Layer: silver.stg_claims]
dbt Analytics Layer (pharma_dbt)
  • Staging view (stg_rx_claims) + source freshness checks
  • SCD Type 2 snapshot (snp_drugs) tracking historical deletes
  • Incremental Gold fact (fct_claims) with 7-day pruning & clustering
  • Enforced schema contracts + automated quality tests
```

## Key Engineering Highlights
- **Access & Cost Governance:** Role separation (`LOADER_ROLE`, `TRANSFORMER_ROLE`, `ANALYST_ROLE`), 60s warehouse auto-suspend, Zero-Copy Cloning, and Time Travel.
- **Partition Pruning:** Combines `incremental_predicates` on `fill_date` with `CLUSTER BY (fill_date, drug_code)` to minimize scan overhead during merges.
- **Schema Contracts & Testing:** Enforces exact column types (`contract: {enforced: true}`) and blocks bad data via generic and custom SQL tests.
