

SELECT distinct state
FROM main.transactions_seed;
| bid_accepted      │
│ *cancelled         │
│ pending_approval  │
│ *closed_paid       │
│ *expired           │
│ *approval_declined

SELECT distinct
transfer_method
FROM main.transactions_seed;
│ unknown          │
│ forward_contract │
│ direct 


SELECT distinct
Termination_reason
FROM main.transaction_termination_reasons_seed;
┌──────────────────────────┐
│    TERMINATION_REASON    │
│         varchar          │
├──────────────────────────┤
│ Buyer Backed Out         │
│ Other                    │
│ Seller Backed Out        │
│ Transferability Issues   │
│ Other * Requires Context │
│ Combining Transactions   │
└──────────────────────────┘