{#- to define a set of transaction states fall into open category #}

{% macro transaction_open_state() %}

  ('bid_accepted', 'pending_approval')

{% endmacro %}
