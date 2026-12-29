with
    order_lines as (
        select * from {{ source('app', 'order_lines') }}
    ),

    final as (
        select
            cast(order_line_id as int) as order_line_id,
            cast(order_id as int) as order_id,
            cast(service_id as int) as service_id,
            cast(is_premium_use as bit) as is_premium_use,
            cast(__ingestion_timestamp__ as datetime2(6)) as ingested_at
        from order_lines
    )

select * from final
