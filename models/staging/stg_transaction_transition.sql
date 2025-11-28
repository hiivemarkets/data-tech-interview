{{ config(
    materialized = 'view',
    tags = ['staging', 'transactions']
) }}

WITH source as (
    SELECT * FROM {{ source('hiive_raw', 'transaction_transitions_seed') }}
),

final AS (
    SELECT

    -- PK
    ID as transition_id,

    -- FK
    TRANSACTION_ID as transaction_id,

    NEW_STATE as new_state,

    -- dates/timestamp 
    cast(TRANSITIONED_AT as timestamp) as transitioned_at,
    cast(INSERTED_AT as timestamp) as transition_created_at
    
    FROM source
    WHERE _FIVETRAN_DELETED = false
)

SELECT *
FROM final

