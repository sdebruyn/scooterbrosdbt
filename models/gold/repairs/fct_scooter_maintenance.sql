with
    work_orders as (
        select * from {{ ref('slv_repair_shops__work_order') }}
    ),

    scooters as (
        select * from {{ ref('dim_scooter') }}
    ),

    repair_shops as (
        select * from {{ ref('dim_repair_shop') }}
    ),

    final as (
        select
            work_orders.work_order_id,
            {{ date_key('work_orders.received_date') }} as received_date_key,
            {{ date_key('work_orders.completed_date') }} as completed_date_key,
            coalesce(scooters.scooter_key, -1) as scooter_key,
            coalesce(repair_shops.repair_shop_key, -1) as repair_shop_key,
            work_orders.invoice_number,
            work_orders.work_description,
            datediff(day, work_orders.received_date, work_orders.completed_date) as downtime_days,
            work_orders.invoice_amount
        from work_orders
        left join scooters
            on scooters.scooter_id = work_orders.scooter_id
        left join repair_shops
            on repair_shops.repair_shop_name = work_orders.repair_shop_name
        where work_orders.scooter_id is not null
    )

select * from final
