{#- 
the latest new_state from transaction_transitions_seed log table should 
equal to the current state value from transactions_seed table

test result: 3 mismatch
#}

{{ config(severity = 'error') }}

SELECT
  ts.id,
  tts.transaction_id,
  ts.state,
  tts.new_state
FROM {{ ref('stg_transactions_seed') }} AS ts
JOIN (
  SELECT
    transaction_id,
    new_state
  FROM {{ ref('stg_transaction_transitions_seed') }}
  QUALIFY ROW_NUMBER() OVER (
    PARTITION BY transaction_id
    ORDER BY transitioned_at DESC
  ) = 1
) AS tts
ON ts.id = tts.transaction_id
WHERE ts.state <> tts.new_state
