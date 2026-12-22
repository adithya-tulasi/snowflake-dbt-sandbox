{{
    config(
        materialized='incremental',
        unique_key='claim_line_sk',
        incremental_strategy='merge',
        on_schema_change='fail',
        incremental_predicates=[
            "DBT_INTERNAL_DEST.fill_date >= DATEADD(day, -7, CURRENT_DATE())"
        ],
        cluster_by=['fill_date', 'drug_code']
    )
}}

SELECT
    claim_line_sk,
    claim_id,
    patient_id,
    drug_code,
    diagnosis_code,
    claim_amount,
    fill_date,
    updated_at,
    CURRENT_TIMESTAMP() AS dbt_updated_at
FROM {{ ref('stg_rx_claims') }}

{% if is_incremental() %}
  -- Only process rows updated since the last Gold watermark
  WHERE updated_at > (SELECT COALESCE(MAX(updated_at), '1900-01-01') FROM {{ this }})
{% endif %}
