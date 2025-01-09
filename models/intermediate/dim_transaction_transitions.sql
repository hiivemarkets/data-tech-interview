
WITH transaction_time AS (

    SELECT
      transaction_id,
      MIN(transitioned_at) AS transaction_open_at,
      MAX(transitioned_at) AS transaction_close_at
    FROM {{ ref('stg_transaction_transitions_seed') }}
    GROUP BY transaction_id

)

SELECT
  transaction_id,
  transaction_open_at,
  transaction_close_at,
  ROUND(
    EXTRACT( 
      EPOCH FROM (transaction_close_at - transaction_open_at)
    ) / (60 * 60),
    2
  ) AS transaction_duration_hours
FROM transaction_time
