SELECT
    MD5(CONCAT(claim_id, '|', COALESCE(diagnosis_code, 'NONE'))) AS claim_line_sk,
    claim_id,
    patient_id,
    drug_code,
    COALESCE(diagnosis_code, 'UNSPECIFIED') AS diagnosis_code,
    claim_amount,
    fill_date,
    updated_at,
    processed_at
FROM {{ source('pharma_silver', 'stg_claims') }}
