{{ config(
    materialized = 'view',
    tags = ['intermediate', 'transactions']
) }}

WITH transactions AS (
    -- transaction attributes and the 'opened_at' timestamp
    SELECT
        transaction_id,
        created_at AS opened_at,
        gross_proceeds,
        transfer_method,
        current_state AS final_state 
    FROM {{ ref('stg_transactions') }}
),

closing_transitions AS (
    -- Identify the earliest time the transaction reached a final, closed state
    SELECT
        transaction_id,
        MIN(transitioned_at) AS closed_at
    FROM {{ ref('stg_transaction_transition') }}
    WHERE new_state IN {{ get_final_transaction_states() }}
    GROUP BY transaction_id
),

all_reasons AS (
    -- Collect all reasons for a transaction, plus assign a business priority rank
    SELECT
        transaction_id,
        termination_reason,
        -- termination reason priority ranking
        {{ get_reason_priority_rank('termination_reason') }} AS reason_priority_rank
    FROM {{ ref('stg_transaction_termination_reason') }}
),

-- Calculates the main reason for every row
ranked_reasons AS (
    SELECT
        transaction_id,
        termination_reason,
        reason_priority_rank,
        -- The window function calculates the main reason for every row in the partition
        FIRST_VALUE(termination_reason) OVER (
            PARTITION BY transaction_id
            ORDER BY reason_priority_rank ASC
            ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING 
        ) AS main_termination_reason 
    FROM all_reasons
),

reasons AS (
    SELECT
        transaction_id,       
        -- all termination reasons linked to the transaction id
        ARRAY_AGG(termination_reason ORDER BY termination_reason) AS termination_reasons_array,
        ANY_VALUE(main_termination_reason) AS main_termination_reason 
    FROM ranked_reasons
    GROUP BY transaction_id
),

final AS (
    SELECT
        t.transaction_id, -- primary key
        t.opened_at,
        c.closed_at,
        t.gross_proceeds,
        t.transfer_method,
        r.termination_reasons_array,  
        r.main_termination_reason,   
        t.final_state,

        -- Calculate Open Duration
        CASE
            WHEN c.closed_at IS NOT NULL AND date_diff('second', t.opened_at, c.closed_at) > 0
            THEN date_diff('second', t.opened_at, c.closed_at)
            ELSE NULL 
        END AS open_duration_seconds,

        -- Flag for easy filtering in BI 
        CASE
            WHEN c.closed_at IS NULL AND t.final_state NOT IN {{ get_final_transaction_states() }}
            THEN TRUE
            ELSE FALSE
        END AS is_currently_open_flag

    FROM transactions AS t
    LEFT JOIN closing_transitions AS c
        ON t.transaction_id = c.transaction_id
    LEFT JOIN reasons AS r
        ON t.transaction_id = r.transaction_id
)

SELECT *
FROM final
