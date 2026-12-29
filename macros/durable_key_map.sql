{#-
    Body of a durable key map: an incremental table that numbers natural keys it has not seen yet after the current maximum.
    Existing keys never change, so a dimension keeps its keys when it is rebuilt.
-#}
{% macro durable_key_map(model, natural_key) -%}
with
    source_rows as (
        select * from {{ ref(model) }}
    ),
{% if is_incremental() %}
    existing_keys as (
        select * from {{ this }}
    ),

    max_key as (
        select
            coalesce(max(durable_key), 0) as max_durable_key
        from existing_keys
    ),
{% endif %}
    natural_keys as (
        select distinct
            cast({{ natural_key }} as varchar(200)) as natural_key
        from source_rows
        where {{ natural_key }} is not null
    ),

    new_keys as (
        select
            natural_keys.natural_key
        from natural_keys
        {%- if is_incremental() %}
        left join existing_keys
            on existing_keys.natural_key = natural_keys.natural_key
        where existing_keys.natural_key is null
        {%- endif %}
    ),

    final as (
        select
            new_keys.natural_key,
            cast(row_number() over (order by new_keys.natural_key){{ " + max_key.max_durable_key" if is_incremental() }} as bigint) as durable_key,
            cast(sysutcdatetime() as datetime2(6)) as assigned_at
        from new_keys
        {%- if is_incremental() %}
        cross join max_key
        {%- endif %}
    )

select * from final
{%- endmacro %}
