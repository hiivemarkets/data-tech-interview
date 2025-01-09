{#- 
  1. When did a specific transaction “close” (e.g. closed_at timestamp for each 
  transaction)?

result limited by 10 rows:
┌──────────────────────────────────────┬─────────────────────────┐
│            transaction_id            │  transaction_close_at   │
│               varchar                │        timestamp        │
├──────────────────────────────────────┼─────────────────────────┤
│ ca22b06c-a67d-47b7-ac26-e5947b231a24 │ 2024-07-16 17:16:19.989 │
│ 1715cf07-4e3e-40d7-8019-a9ad6329b3fa │ 2024-08-24 00:03:57.479 │
│ 064ddef1-b990-467f-a12e-7768bb4ca7b8 │ 2024-08-23 20:14:06.772 │
│ e76ffa92-3659-4012-b094-8cdc30f0ebbc │ 2024-08-19 23:21:59.386 │
│ a217279d-4864-44bf-bfc3-e107b32b3824 │ 2024-08-16 14:36:00.371 │
│ 4e99283d-d22d-42da-b173-b0ecbb2976cf │ 2024-08-14 15:58:45.685 │
│ 7dd63013-1910-4f4d-af1a-2c75c2798e24 │ 2024-08-01 23:55:38.189 │
│ 07743bda-f569-436a-9dda-8767513ef4a4 │ 2024-07-25 21:33:01.884 │
│ 98650fcb-bc45-4c59-a2a2-10af17d35cf1 │ 2024-07-26 20:47:43.707 │
│ f4c502f6-32f2-4525-af06-d2c7b7c34133 │ 2024-08-21 18:40:25.972 │
├──────────────────────────────────────┴─────────────────────────┤
│ 10 rows                                              2 columns │
└────────────────────────────────────────────────────────────────┘
#}

SELECT
  transaction_id,
  transaction_close_at
FROM {{ ref('fct_transaction_metrics') }};


{#- 
  2. What is the average time a transaction is “open”, across months?

/* simple average for positive duration transactions */
┌────────────────────────────────┐
│ avg_transaction_duration_hours │
│             double             │
├────────────────────────────────┤
│                          283.1 │
└────────────────────────────────┘

/* average by year_month for positive duration transactions */
┌────────────┬─────────────────────────────────────────┐
│ year_month │ avg_transaction_duration_hours_by_month │
│  varchar   │                 double                  │
├────────────┼─────────────────────────────────────────┤
│ 2024-07    │                                   326.9 │
│ 2024-08    │                                   251.7 │
│ 2024-09    │                                   244.2 │
│ 2024-10    │                                    50.8 │
└────────────┴─────────────────────────────────────────┘

#}

/* average for all positive duration transactions */
SELECT
  ROUND(
    AVG(transaction_duration_hours)
    ,1
  ) AS avg_transaction_duration_hours
FROM {{ ref('fct_transaction_metrics') }}
WHERE transaction_duration_hours > 0;

/* average by year_month for all positive duration transactions  */
SELECT
  STRFTIME('%Y-%m', transaction_open_at) AS year_month,
  ROUND(
    AVG(transaction_duration_hours)
    ,1
  ) AS avg_transaction_duration_hours_by_month
FROM {{ ref('fct_transaction_metrics') }}
WHERE transaction_duration_hours > 0
GROUP BY STRFTIME('%Y-%m', transaction_open_at)
ORDER BY year_month;


{#- 
  3. What are the most common termination reasons for transactions?

duplications:
┌──────────────────────────────────────┬─────────────────────────────────────────────────┬─────────────────────────────┐
│            TRANSACTION_ID            │               termination_reason                │ count_of_termination_reason │
│               varchar                │                     varchar                     │            int64            │
├──────────────────────────────────────┼─────────────────────────────────────────────────┼─────────────────────────────┤
│ 486450b9-c47c-4fe7-825e-df019e070404 │ Buyer Backed Out,Transferability Issues         │                           2 │
│ db79292e-ca7e-4d91-a0dd-9ea7432bc579 │ Buyer Backed Out,Other * Requires Context       │                           2 │
│ e362dc38-12f9-4912-bba7-6c4f9e5774ec │ Transferability Issues,Other * Requires Context │                           2 │
│ 85e6cc20-cda3-4496-a244-6fb622b04c0a │ Seller Backed Out,Transferability Issues        │                           2 │
│ e5969ade-516b-41d1-b4e7-ee78f625a8ac │ Other * Requires Context,Seller Backed Out      │                           2 │
│ e90cf63b-0d9d-4aec-9ea5-d3b1f827fc7c │ Buyer Backed Out,Seller Backed Out              │                           2 │
│ 112bafca-8fa6-41c5-8420-6b8323066a7e │ Buyer Backed Out,Seller Backed Out              │                           2 │
│ b4cc458c-ada7-45f6-9855-8ae5ce192b8b │ Seller Backed Out,Transferability Issues        │                           2 │
│ 5e26332f-1b3c-4ba7-b91c-4d5fb84f11a5 │ Seller Backed Out,Other * Requires Context      │                           2 │
│ cf855cb1-8f19-402f-80c5-ae0dda3d24fe │ Seller Backed Out,Transferability Issues        │                           2 │
│ 47fc2191-7ac5-497a-ad69-d058653e1531 │ Buyer Backed Out,Other * Requires Context       │                           2 │
│ 83b6ae77-3d6b-4f1f-9a5a-9971b4e29d93 │ Other * Requires Context,Buyer Backed Out       │                           2 │
│ 8a8c92c8-484c-4e89-986c-f930c5ac86d2 │ Transferability Issues,Transferability Issues   │                           2 │
├──────────────────────────────────────┴─────────────────────────────────────────────────┴─────────────────────────────┤
│ 13 rows                                                                                                    3 columns │
└──────────────────────────────────────────────────────────────────────────────────────────────────────────────────────┘

result ignoring duplicated transition_id for multiple reasons:
┌────────────────────┬─────────────────────────────┐
│ TERMINATION_REASON │ count_of_termination_reason │
│      varchar       │            int64            │
├────────────────────┼─────────────────────────────┤
│ Buyer Backed Out   │                         492 │
└────────────────────┴─────────────────────────────┘
#}

/* duplication results query: */
SELECT
  transaction_id,
  STRING_AGG (termination_reason, ',') AS termination_reason,
  COUNT(termination_reason) AS count_of_termination_reason
FROM {{ ref('transaction_termination_reasons_seed') }}
GROUP BY transaction_id
HAVING COUNT(termination_reason) > 1;

/* Given no patterns from the table to eliminate the error, will do a quick 
count over the reasons regardless of the duplicated transaction_id */
SELECT
  termination_reason,
  COUNT(termination_reason) AS count_of_termination_reason
FROM {{ ref('transaction_termination_reasons_seed') }}
GROUP BY termination_reason
QUALIFY DENSE_RANK() OVER (
  ORDER BY count_of_termination_reason DESC
) = 1;


{#-
  4. Visualize the highest gross proceeds per transfer method

┌──────────────────┬────────────────────────┐
│ TRANSFER_METHOD  │ highest_gross_proceeds │
│     varchar      │         int32          │
├──────────────────┼────────────────────────┤
│ unknown          │                2468525 │
│ forward_contract │                4331158 │
│ direct           │                4478326 │
└──────────────────┴────────────────────────┘
#}

SELECT
  transfer_method,
  MAX(gross_proceeds) AS highest_gross_proceeds
FROM {{ ref('fct_transaction_metrics') }}
GROUP BY transfer_method;

