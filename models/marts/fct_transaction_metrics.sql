{#- 
  TODO:
    join transaction termination reasons if duplication reason cause found
#}

  SELECT
  id AS transaction_id,
  bid_id,
  state,
  dtt.transaction_open_at,
  dtt.transaction_close_at,
  dtt.transaction_duration_hours,
  transfer_method,
  inserted_at,
  company_id,
  num_shares,
  price_per_share,
  gross_proceeds
  FROM {{ ref('stg_transactions_seed') }} AS st
  LEFT JOIN {{ ref('dim_transaction_transitions')}} AS dtt
  ON st.id = dtt.transaction_id
