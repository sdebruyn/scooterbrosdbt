with
    work_orders as (
        select * from {{ ref('slv_repair_shops__work_order') }}
    ),

    orders as (
        select * from {{ ref('slv_app__order') }}
    ),

    customers as (
        select * from {{ ref('dim_customer') }}
    ),

    vehicles as (
        select * from {{ ref('dim_vehicle') }}
    ),

    locations as (
        select * from {{ ref('dim_location') }}
    ),

    repair_shops as (
        select * from {{ ref('dim_repair_shop') }}
    ),

    final as (
        select
            work_orders.work_order_id,
            work_orders.order_id,
            {{ date_key('work_orders.received_date') }} as received_date_key,
            {{ date_key('work_orders.completed_date') }} as completed_date_key,
            coalesce(customers.customer_key, -1) as customer_key,
            coalesce(vehicles.vehicle_key, -1) as vehicle_key,
            coalesce(locations.location_key, -1) as dropoff_location_key,
            coalesce(repair_shops.repair_shop_key, -1) as repair_shop_key,
            work_orders.invoice_number,
            work_orders.work_description,
            datediff(day, work_orders.received_date, work_orders.completed_date) as repair_days,
            work_orders.invoice_amount
        from work_orders
        left join orders
            on orders.order_id = work_orders.order_id
        left join customers
            on customers.customer_id = orders.customer_id
            and customers.valid_from <= orders.requested_at
            and customers.valid_to > orders.requested_at
        left join vehicles
            on vehicles.license_plate = orders.license_plate
        left join locations
            on locations.location_id = orders.dropoff_location_id
        left join repair_shops
            on repair_shops.repair_shop_name = work_orders.repair_shop_name
        where work_orders.order_id is not null
    )

select * from final
