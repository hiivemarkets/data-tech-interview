{#- 
A transaction should not have been in the open/close state for more than once

test result: 168 duplicated open/close state
#}

{{ config(severity = 'warn') }}

SELECT
  transaction_id,
  is_transaction_open,
  COUNT(transaction_id)
FROM {{ ref('stg_transaction_transitions_seed') }}
GROUP BY transaction_id, is_transaction_open
HAVING COUNT(transaction_id) > 1
