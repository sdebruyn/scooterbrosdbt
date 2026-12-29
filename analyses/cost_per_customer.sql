{% set costs = ['rider_cost', 'vehicle_cost', 'impound_cost'] %}
select
    customer_key,
{% for cost in costs %}
    sum({{ cost }}) as {{ cost }}
{%- if not loop.last %},{% endif %}
{% endfor %}
from {{ ref('fct_order') }}
group by all
