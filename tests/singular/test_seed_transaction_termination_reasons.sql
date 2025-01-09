{#- 
  transaction_id from transaction_termination_reasons table should should not 
  have multiple termination reasons returned from the same transaction_id.

  test result: 13 failures
#}

{{ config(severity = 'warn') }}

SELECT
  transaction_id,
  STRING_AGG(termination_reason, ', ') AS termination_reason,
  COUNT(termination_reason) AS count_of_termination_reason
FROM {{ ref('transaction_termination_reasons_seed') }}
GROUP BY transaction_id
HAVING COUNT(termination_reason) > 1
