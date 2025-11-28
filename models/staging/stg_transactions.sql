{{
    config(
        materialized='view' ,
        tags = ['staging', 'transactions']
    )
}}

WITH source AS (
    SELECT * FROM {{ source('hiive_raw', 'transactions_seed') }}
),

final AS (
    SELECT
        -- primary key
        ID AS transaction_id,
        
        -- fks
        BID_ID AS bid_id,
        COMPANY_ID AS company_id,

        -- attribute
        STATE AS current_state,
        TRANSFER_METHOD as transfer_method,
        
        -- metrics
        NUM_SHARES AS num_shares,
        PRICE_PER_SHARE AS price_per_share,
        TRY_CAST(GROSS_PROCEEDS AS numeric)  AS gross_proceeds,
        
        -- date/timestamp
        cast(INSERTED_AT as timestamp) AS created_at,
        
    FROM source
    WHERE _FIVETRAN_DELETED = false -- Filter out soft-deleted records
)

SELECT * 
FROM final
