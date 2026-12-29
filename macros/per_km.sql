{#- Amount per kilometer; null for a distance of 0 kilometers. -#}
{% macro per_km(amount, distance_km, scale=2) -%}
    cast({{ amount }} / nullif({{ distance_km }}, 0) as decimal(10, {{ scale }}))
{%- endmacro %}
