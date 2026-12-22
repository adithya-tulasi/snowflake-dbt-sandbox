# Pharma Rx Claims Lakehouse: Snowflake, Snowpark & dbt

End-to-end data engineering reference pipeline built using **Snowflake**, **Snowpark Python**, **dbt**, and **Apache Airflow**.

## Architecture

```mermaid
flowchart TD
    A["Bronze: Raw JSON Events (VARIANT)"] -->|"Append-Only Stream (s_raw_claims)"| B["Snowpark Python Stored Procedure<br/>(FLATTEN + ROW_NUMBER + Table.merge)"]
    B --> C["Silver: stg_claims"]
    C --> D["dbt Staging View (stg_rx_claims)<br/>+ Source Freshness SLA"]
    D --> E["dbt Incremental Gold Fact (fct_claims)<br/>(7-Day Pruning + CLUSTER BY + Enforced Contract)"]
    F["Silver: dim_drugs_raw"] --> G["dbt SCD Type 2 Snapshot (snp_drugs)<br/>(invalidate_hard_deletes=True)"]
```

## Key Engineering Highlights
- **Access & Cost Governance:** Role separation (`LOADER_ROLE`, `TRANSFORMER_ROLE`, `ANALYST_ROLE`), 60s warehouse auto-suspend, Zero-Copy Cloning (`CLONE`), and Time Travel.
- **Lazy Snowpark Pushdown:** Transpiles Python DataFrame transformations (`LATERAL FLATTEN`, `Window.partition_by`, and `Table.merge` with `EQUAL_NULL`) into distributed Snowflake SQL with zero data pulled to Python memory.
- **Micro-Partition Pruning:** Combines `incremental_predicates` on `fill_date` with `CLUSTER BY (fill_date, drug_code)` to minimize scan overhead during incremental merges.
- **Schema Contracts & Testing:** Enforces exact column types (`contract: {enforced: true}`) with `on_schema_change='fail'` alongside SCD2 history tracking and generic/singular SQL tests.

