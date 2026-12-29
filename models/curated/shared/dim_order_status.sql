with
    order_statuses as (
        select * from {{ ref('order_statuses') }}
    ),

    final as (
        select
            order_statuses.order_status,
            order_statuses.description
        from order_statuses
    )

select * from final
