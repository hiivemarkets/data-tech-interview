{{ config(
    materialized = 'table',
    tags = ['marts', 'transactions']
) }}

WITH base AS (
    SELECT *
    FROM {{ ref('int_transactions_metrics') }}
),

final AS (

SELECT
    -- Primary key
    transaction_id,
    
    -- Date/Timestamps
    opened_at,
    closed_at,
    
    -- Metrics
    open_duration_seconds,
    gross_proceeds,    
    
    -- Termination realted Fields
    main_termination_reason,    
    termination_reasons_array, 
    
    -- Other Dimensions
    transfer_method,
    final_state,
    is_currently_open_flag
    
FROM base
)

SELECT *
FROM final
