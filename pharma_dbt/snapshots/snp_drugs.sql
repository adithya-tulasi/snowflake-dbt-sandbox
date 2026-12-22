{% snapshot snp_drugs %}

{{
    config(
      target_database='PHARMA_DW',
      target_schema='GOLD',
      unique_key='drug_code',
      strategy='timestamp',
      updated_at='updated_at',
      invalidate_hard_deletes=True
    )
}}

SELECT
    drug_code,
    drug_name,
    formulary_tier,
    unit_price,
    updated_at
FROM PHARMA_DW.SILVER.DIM_DRUGS_RAW

{% endsnapshot %}
