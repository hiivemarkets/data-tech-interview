{{ config(
    materialized = 'view',
    tags = ['staging', 'transactions']
) }}

WITH source AS (
    SELECT * FROM {{ source('hiive_raw', 'transaction_termination_reasons_seed') }}
),

final AS (
    SELECT
    TRANSACTION_ID AS transaction_id,
    TERMINATION_REASON AS termination_reason    
    FROM source
)

SELECT * 
FROM final 

