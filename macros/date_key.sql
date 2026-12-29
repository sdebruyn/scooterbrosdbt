{#- Integer key yyyymmdd of a date in dim_date; -1 for an empty date and for a date outside the calendar range. -#}
{% macro date_key(column) -%}
    case
        when cast({{ column }} as date) between cast('{{ var("calendar_start_date") }}' as date) and cast('{{ var("calendar_end_date") }}' as date)
            then cast(convert(char(8), cast({{ column }} as date), 112) as int)
        else -1
    end
{%- endmacro %}
