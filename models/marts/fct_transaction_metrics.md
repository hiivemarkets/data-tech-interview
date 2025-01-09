{% docs fct_transaction_metrics %}

## Table of Contents

 1. [Summary](#subheading-1)
 2. [Transformation](#subheading-2)

## Summary
This is a marts transformation model to combine intermediate dimentional models
for transactions to the stage base transactions table as the last step before BI
tools presentation and others business analysis.

## Transformation
1. LEFT JOIN `dim_transaction_transitions` to get transaction_transition 
open/close time and duration_hours to the stage source transactions table 
`stg_transactions_seed` to uinon dimentional information.

{% enddocs %}