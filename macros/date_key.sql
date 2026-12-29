{#- Integer key yyyymmdd of a date in dim_date. -#}
{% macro date_key(column) -%}
    cast(convert(char(8), cast({{ column }} as date), 112) as int)
{%- endmacro %}
