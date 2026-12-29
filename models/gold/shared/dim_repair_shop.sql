with
    work_orders as (
        select * from {{ ref('slv_repair_shops__work_order') }}
    ),

    repair_shop_keys as (
        select * from {{ ref('slv_keys__repair_shop') }}
    ),

    {# Every work order repeats the details of the shop; the latest one wins. #}
    repair_shops as (
        select
            work_orders.repair_shop_name,
            work_orders.repair_shop_zone,
            work_orders.specialization
        from work_orders
        qualify row_number() over (partition by work_orders.repair_shop_name order by work_orders.received_date desc, work_orders.work_order_id desc) = 1
    ),

    final as (
        select
            repair_shop_keys.durable_key as repair_shop_key,
            repair_shops.repair_shop_name,
            repair_shops.repair_shop_zone,
            repair_shops.specialization
        from repair_shops
        inner join repair_shop_keys
            on repair_shop_keys.natural_key = repair_shops.repair_shop_name
        union all
        select -1, 'Unknown', 'Unknown', 'Unknown'
    )

select * from final
