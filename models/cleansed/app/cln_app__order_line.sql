with
    order_lines as (
        select * from {{ source('app', 'order_lines') }}
    ),

    final as (
        select
            cast(order_line_id as int) as order_line_id,
            cast(order_id as int) as order_id,
            cast(service_id as int) as service_id,
            cast(is_premium_use as bit) as is_premium_use
        from order_lines
    )

select * from final
