{% macro get_final_transaction_states() %}
    -- Macro to centralize the business rules to return set of transaction states considered "closed"  to consolidate business rules in one place
    (
        'cancelled',
        'expired',
        'closed_paid',
        'approval_declined'
    )
{% endmacro %}

{% macro get_reason_priority_rank(reason_column) %}
    -- Macro to centralize the business rule for prioritizing termination reasons.
    -- Made up priorities as per my understanding
    -- we have 13 trx_id with more than 1 reason
    CASE {{ reason_column }}
        WHEN 'Seller Backed Out' THEN 1
        WHEN 'Buyer Backed Out' THEN 2
        WHEN 'Transferability Issues' THEN 3
        ELSE 99 -- Default lowest priority for 'Other'
    END
{% endmacro %}