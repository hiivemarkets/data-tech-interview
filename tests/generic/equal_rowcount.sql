{#- 
  Sourced from:
  https://github.com/dbt-labs/dbt-utils/blob/main/macros/generic_tests/equal_rowcount.sql
  compare row_count from two tables
#}


{% test equal_rowcount(model, compare_model, group_by_columns = []) %}
    {%- if group_by_columns|length > 0 %}
        {% set select_gb_cols = group_by_columns|join(', ') + ', ' %}
        {% set join_gb_cols %}
            {% for c in group_by_columns %}
                and a.{{ c }} = b.{{ c }}
            {% endfor %}
        {% endset %}
        {% set groupby_gb_cols = 'group by ' + group_by_columns|join(', ') %}
    {%- else %}
        {% set select_gb_cols = '' %}
        {% set join_gb_cols = '' %}
        {% set groupby_gb_cols = '' %}
    {%- endif %}

    {#-- Create a fake join key to ensure we don't encounter issues with nulls during join --#}
    {% set fake_key = 'id_dbtutils_test_equal_rowcount' %}

    with a as (
        select 
            {{ select_gb_cols }}
            1 as {{ fake_key }},
            count(*) as count_a
        from {{ model }}
        {{ groupby_gb_cols }}
    ),
    b as (
        select 
            {{ select_gb_cols }}
            1 as {{ fake_key }},
            count(*) as count_b
        from {{ compare_model }}
        {{ groupby_gb_cols }}
    ),
    final as (
        select
            {% for c in group_by_columns -%}
                a.{{ c }} as {{ c }}_a,
                b.{{ c }} as {{ c }}_b,
            {% endfor %}
            count_a,
            count_b,
            abs(count_a - count_b) as diff_count
        from a
        full join b
        on
            a.{{ fake_key }} = b.{{ fake_key }}
            {{ join_gb_cols }}
    )

    select * from final
    where diff_count > 0
{% endtest %}
