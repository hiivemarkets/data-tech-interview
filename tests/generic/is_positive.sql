{#- A generic test to be implemented in model yml tests block #}

{% test is_positive(model, column_name) %}
    
    select *
    from {{ model }}
    where {{ column_name }} < 0

{% endtest %}
