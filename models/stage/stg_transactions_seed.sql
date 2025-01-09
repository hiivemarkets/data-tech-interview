{#-
  1. REMOVE: _fivetran_deleted records; _fivetran_synced column
  2. cast inserted_at as timestamp for future calculations
#}

SELECT
  id,
  bid_id,
  state,
  transfer_method,
  CAST(inserted_at AS TIMESTAMP) AS inserted_at,
  company_id,
  num_shares,
  price_per_share,
  gross_proceeds
FROM {{ ref('transactions_seed') }}
WHERE _fivetran_deleted = false
