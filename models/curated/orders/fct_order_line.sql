with
    order_lines as (
        select * from {{ ref('cln_app__order_line') }}
    ),

    orders as (
        select * from {{ ref('cln_app__order') }}
    ),

    transactions as (
        select * from {{ ref('cln_buckme__transaction') }}
    ),

    premium_uses as (
        select * from {{ ref('base_order__premium_use') }}
    ),

    customers as (
        select * from {{ ref('dim_customer') }}
    ),

    vehicles as (
        select * from {{ ref('dim_vehicle') }}
    ),

    services as (
        select * from {{ ref('dim_service') }}
    ),

    locations as (
        select * from {{ ref('dim_location') }}
    ),

    {# The first line of an order carries the accrued Premium revenue, so the order counts it once. #}
    line_revenue as (
        select
            order_lines.order_line_id,
            coalesce(transactions.amount, 0) as charged_amount,
            case
                when row_number() over (partition by order_lines.order_id order by order_lines.order_line_id) = 1 then coalesce(premium_uses.accrued_revenue, 0)
                else cast(0 as decimal(10, 2))
            end as accrued_premium_revenue
        from order_lines
        left join transactions
            on transactions.order_line_id = order_lines.order_line_id
        left join premium_uses
            on premium_uses.order_id = order_lines.order_id
    ),

    final as (
        select
            order_lines.order_line_id,
            order_lines.order_id,
            {{ date_key('orders.requested_at') }} as requested_date_key,
            {{ date_key('orders.delivered_at') }} as delivered_date_key,
            coalesce(customers.customer_key, -1) as customer_key,
            coalesce(vehicles.vehicle_key, -1) as vehicle_key,
            coalesce(services.service_key, -1) as service_key,
            coalesce(pickup_locations.location_key, -1) as pickup_location_key,
            coalesce(dropoff_locations.location_key, -1) as dropoff_location_key,
            orders.order_status,
            order_lines.is_premium_use,
            line_revenue.charged_amount,
            line_revenue.accrued_premium_revenue,
            cast(line_revenue.charged_amount + line_revenue.accrued_premium_revenue as decimal(10, 2)) as revenue
        from order_lines
        left join orders
            on orders.order_id = order_lines.order_id
        inner join line_revenue
            on line_revenue.order_line_id = order_lines.order_line_id
        left join customers
            on customers.customer_id = orders.customer_id
            and customers.valid_from <= orders.requested_at
            and customers.valid_to > orders.requested_at
        left join vehicles
            on vehicles.license_plate = orders.license_plate
        left join services
            on services.service_id = order_lines.service_id
        left join locations as pickup_locations
            on pickup_locations.location_id = orders.pickup_location_id
        left join locations as dropoff_locations
            on dropoff_locations.location_id = orders.dropoff_location_id
    )

select * from final
