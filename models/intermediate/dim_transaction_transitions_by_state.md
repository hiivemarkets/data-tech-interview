{% docs dim_transaction_transitions_by_state %}

## Table of Contents

 1. [Summary](#subheading-1)
 2. [Transformation](#subheading-2)
 3. [Tests](#sub-heading-3)

## Summary
This is an intermediate transformation model to extract dimentional information 
from the source seed table `transactions_transitions_seed`, and to be prepared 
for joins to transaction related models to return values for transaction time
and duration.

## Transformation
1. Extract `transitionsed_at` timestamp column from 
`stg_transaction_transitions_seed` based on `is_transaction_open` 
column = true/false for open/closed time.
    * `transaction_open_at` column: assume 'bid_accepted' transaction 
    `new_state` is always the beginning stage of a transaction.
    * `transaction_closed_at` column: given the source data has duplication on 
    each state, will query the lastest `transitioned_at` timestamp for the 
    `transaction_close_at` column.
2. Full Join transaction open/close time tables together to get a full list of
transactions with `transaction_close_at` and `transaction_open_at` timestamps, 
and to calculate timestamp differnece to get the duration in hours round 
to 2 decimal place for each transaction_id.
    * If a transaction doesn't have a(n) open/close time, it will return 
    null for duration

## Tests
1. `stg_transactions_seed` should have the same transactions with 
`dim_transaction_transitions`
    * equal_rowcount
    * relationships
2. `transaction_duration_hours` should be a positive value
    * is_positive


{% enddocs %}