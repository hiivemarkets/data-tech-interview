{#-
  REMOVE:
  - _fivetran_deleted records,; _fivetran_synced column
  - transaction new_state duplications:
    retain the latest record for every new_state
  ADD:
  - boolean transaction state column for open/closed
#}

SELECT
  id,
  CAST(inserted_at AS TIMESTAMP) AS inserted_at,
  {#- FIX:
    this column doesn't have description in github:
    CAST(updated_at AS TIMESTAMP) AS updated_at,
  #}
  transaction_id,
  new_state,
  CAST(transitioned_at AS TIMESTAMP) AS transitioned_at,
  CASE
    WHEN new_state IN {{ transaction_open_state() }} THEN true
    ELSE false
  END AS is_transaction_open
FROM {{ ref('transaction_transitions_seed') }}
WHERE _fivetran_deleted = false
QUALIFY ROW_NUMBER() OVER (
  PARTITION BY transaction_id, new_state
  ORDER BY transitioned_at DESC
) = 1
