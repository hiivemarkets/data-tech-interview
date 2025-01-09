{#-
  model to be used if stage of transaction transition is not following the
  right order as it should be; and more flexible in modify open and close time
  if definitions changed for these two
#}

{{
  config(
    enabled = False
  )
}}

{#- assume 'bid_accepted' is always the first opening stage #}

WITH transaction_opentime AS (

    SELECT
      transaction_id,
      transitioned_at AS transaction_open_at
    FROM {{ ref('stg_transaction_transitions_seed') }}
    WHERE new_state = 'bid_accepted'

),

{#- 
  test warning on duplicated state for a transaction_id, remove existing
  duplication from source data 
#}

transaction_closetimes AS (

  SELECT
    transaction_id,
    transitioned_at AS transaction_close_at,
  FROM {{ ref('stg_transaction_transitions_seed') }}
  WHERE is_transaction_open = false
  QUALIFY ROW_NUMBER() OVER (
    PARTITION BY transaction_id
    ORDER BY transaction_close_at DESC
  ) = 1

)

SELECT
  COALESCE(tro.transaction_id, trc.transaction_id) AS transaction_id,
  transaction_open_at,
  transaction_close_at,
  ROUND(
    EXTRACT( 
      EPOCH FROM (trc.transaction_close_at - tro.transaction_open_at)
    ) / (60 * 60),
    2
  ) AS transaction_duration_hours
FULL JOIN transaction_closetimes AS trc
USING (transaction_id)
