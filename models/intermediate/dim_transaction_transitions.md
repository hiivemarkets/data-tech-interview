{% docs dim_transaction_transitions %}

## Table of Contents

 1. [Summary](#subheading-1)
 2. [Transformation](#subheading-2)
 3. [Tests](#sub-heading-3)

## Summary
This is an intermediate transformation model to extract dimentional information 
from the source seed table `transactions_transitions_seed`, and to be prepared 
for joins to transactions' related models to return values for transaction time
and duration.

## Transformation
1. Extract the minimum and maximum timestamp from `transitionsed_at` column in 
`stg_transaction_transitions_seed` as `transaction_open_at` and
`transaction_closed_at`
2. Return a full list of transactions with `transaction_close_at` and 
`transaction_open_at` timestamps, and to calculate timestamp differnece to 
 get the traaction duration in hours rounded to 2 decimal place for each 
 transaction_id.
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