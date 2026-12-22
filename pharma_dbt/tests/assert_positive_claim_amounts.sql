-- Singular test: returns failing rows where claim_amount is non-positive
SELECT
    claim_line_sk,
    claim_id,
    claim_amount
FROM {{ ref('fct_claims') }}
WHERE claim_amount <= 0
