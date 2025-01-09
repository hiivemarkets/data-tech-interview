{#- 
the transaction_transitions_seed log table's inserted_at time should
be euqal to a transaction inserted_at time has from transactions_seed table

test result: 367 mismatch
#}

{{ config(severity = 'error') }}

SELECT
  ts.id,
  tts.transaction_id,
  ts.inserted_at,
  tts.transaction_inserted_at
FROM {{ ref('stg_transactions_seed') }} AS ts
JOIN (
  SELECT
    transaction_id,
    inserted_at AS transaction_inserted_at
  FROM {{ ref('stg_transaction_transitions_seed') }}
  QUALIFY ROW_NUMBER() OVER (
    PARTITION BY transaction_id
    ORDER BY inserted_at ASC
  ) = 1
) AS tts
ON ts.id = tts.transaction_id
WHERE ts.inserted_at <> tts.transaction_inserted_at
