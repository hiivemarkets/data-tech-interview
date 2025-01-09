{% docs col_bid_id %}
  The unique identifier of the accepted bid associated with the transaction.
{% enddocs %}

{% docs col_company_id %}
  The unique identifier of the issuing company of the shares.
{% enddocs %}

{% docs col_gross_proceeds %}
  The revenue value of the transaction (number of shares multiplied by the 
  price per share).
{% enddocs %}

{% docs col_inserted_at %}
  When the transaction record was created.
{% enddocs %}

{% docs col_is_transaction_open %}
  The boolean identifier for whether a transaction is open/close base on 
  transaction_state values. Transactions in cancelled, expired, 
  closed_paid, approval_declined states are with false as its value.
{% enddocs %}

{% docs col_num_shares %}
  The number of shares associated with each transaction.
{% enddocs %}

{% docs col_price_per_share %}
  The price per share of the transaction.
{% enddocs %}

{% docs col_termination_reasons %}
  The reason(s) a transaction was terminated.
{% enddocs %}

{% docs col_transaction_close_at %}
  The last transaction transitioned_at time of a close state transaction.
{% enddocs %}

{% docs col_transaction_duration_hours %}
  The duration time in hour rounded to 2 decimal place for a transaction
  transitioned from open to close state.
{% enddocs %}

{% docs col_transaction_id %}
  The unique identifier of the transaction.
{% enddocs %}

{% docs col_transaction_inserted_at %}
  When the transaction record was created.
{% enddocs %}

{% docs col_transaction_open_at %}
  The transaction transitioned_at time of a bid_accepted state transaction.
{% enddocs %}

{% docs col_transaction_state %}
  The current state of the transaction. Transactions in cancelled, expired, 
  closed_paid, approval_declined states are no longer "active".
{% enddocs %}

{% docs col_transaction_transition_id %}
  The unique identifier of the transaction transition.
{% enddocs %}

{% docs col_transfer_method %}
  The method of transfer of the transaction.
{% enddocs %}

{% docs col_transitioned_at %}
  When the transaction moved into a new state
{% enddocs %}
