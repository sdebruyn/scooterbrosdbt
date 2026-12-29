with
    orders as (
        select * from {{ ref('cln_app__order') }}
    ),

    order_lines as (
        select * from {{ ref('fct_order_line') }}
    ),

    rides as (
        select * from {{ ref('fct_ride') }}
    ),

    vehicle_repairs as (
        select * from {{ ref('fct_vehicle_repair') }}
    ),

    impound_retrievals as (
        select * from {{ ref('fct_impound_retrieval') }}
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

    order_revenue as (
        select
            order_lines.order_id,
            max(cast(order_lines.is_premium_use as int)) as has_premium_use,
            sum(order_lines.charged_amount) as charged_amount,
            sum(order_lines.accrued_premium_revenue) as accrued_premium_revenue,
            sum(order_lines.revenue) as revenue
        from order_lines
        group by order_lines.order_id
    ),

    ride_costs as (
        select
            rides.order_id,
            count(*) as ride_count,
            sum(rides.distance_km) as distance_km,
            sum(rides.rider_fee) as rider_cost,
            sum(rides.scooter_cost) as scooter_cost,
            sum(rides.fuel_cost) as fuel_cost
        from rides
        group by rides.order_id
    ),

    first_rides as (
        select
            rides.order_id,
            rides.rider_key,
            rides.scooter_key
        from rides
        qualify row_number() over (partition by rides.order_id order by rides.departed_at, rides.ride_id) = 1
    ),

    repair_costs as (
        select
            vehicle_repairs.order_id,
            sum(vehicle_repairs.invoice_amount) as repair_cost
        from vehicle_repairs
        group by vehicle_repairs.order_id
    ),

    impound_costs as (
        select
            impound_retrievals.order_id,
            sum(impound_retrievals.impound_cost) as impound_cost
        from impound_retrievals
        group by impound_retrievals.order_id
    ),

    order_amounts as (
        select
            orders.order_id,
            cast(coalesce(order_revenue.has_premium_use, 0) as bit) as is_premium_use,
            cast(coalesce(ride_costs.ride_count, 0) as int) as ride_count,
            cast(coalesce(ride_costs.distance_km, 0) as decimal(8, 2)) as distance_km,
            cast(coalesce(order_revenue.charged_amount, 0) as decimal(12, 2)) as charged_amount,
            cast(coalesce(order_revenue.accrued_premium_revenue, 0) as decimal(12, 2)) as accrued_premium_revenue,
            cast(coalesce(order_revenue.revenue, 0) as decimal(12, 2)) as revenue,
            cast(coalesce(ride_costs.rider_cost, 0) as decimal(12, 2)) as rider_cost,
            cast(coalesce(ride_costs.scooter_cost, 0) as decimal(12, 2)) as scooter_cost,
            cast(coalesce(repair_costs.repair_cost, 0) + coalesce(ride_costs.fuel_cost, 0) as decimal(12, 2)) as vehicle_cost,
            cast(coalesce(ride_costs.fuel_cost, 0) as decimal(12, 2)) as fuel_cost,
            cast(coalesce(impound_costs.impound_cost, 0) as decimal(12, 2)) as impound_cost
        from orders
        left join order_revenue
            on order_revenue.order_id = orders.order_id
        left join ride_costs
            on ride_costs.order_id = orders.order_id
        left join repair_costs
            on repair_costs.order_id = orders.order_id
        left join impound_costs
            on impound_costs.order_id = orders.order_id
    ),

    order_margins as (
        select
            order_amounts.*,
            cast(
                order_amounts.revenue - order_amounts.rider_cost - order_amounts.scooter_cost - order_amounts.vehicle_cost - order_amounts.impound_cost
            as decimal(12, 2)) as contribution_margin
        from order_amounts
    ),

    final as (
        select
            orders.order_id,
            {{ date_key('orders.requested_at') }} as requested_date_key,
            {{ date_key('orders.delivered_at') }} as delivered_date_key,
            coalesce(customers.customer_key, -1) as customer_key,
            coalesce(vehicles.vehicle_key, -1) as vehicle_key,
            coalesce(first_rides.rider_key, -1) as rider_key,
            coalesce(first_rides.scooter_key, -1) as scooter_key,
            coalesce(pickup_locations.location_key, -1) as pickup_location_key,
            coalesce(dropoff_locations.location_key, -1) as dropoff_location_key,
            orders.order_status,
            orders.requested_at,
            orders.delivered_at,
            orders.returned_at,
            datediff(minute, orders.requested_at, orders.delivered_at) as lead_time_minutes,
            order_margins.ride_count,
            order_margins.distance_km,
            case when order_margins.ride_count > 0 then cast(floor(order_margins.distance_km / 5) * 5 as int) end as distance_band_km,
            order_margins.is_premium_use,
            order_margins.charged_amount,
            order_margins.accrued_premium_revenue,
            order_margins.revenue,
            order_margins.rider_cost,
            order_margins.scooter_cost,
            order_margins.vehicle_cost,
            order_margins.fuel_cost,
            order_margins.impound_cost,
            order_margins.contribution_margin,
            cast(case when order_margins.contribution_margin > 0 then 1 else 0 end as bit) as is_profitable
        from orders
        inner join order_margins
            on order_margins.order_id = orders.order_id
        left join first_rides
            on first_rides.order_id = orders.order_id
        left join customers
            on customers.customer_id = orders.customer_id
            and customers.valid_from <= orders.requested_at
            and customers.valid_to > orders.requested_at
        left join vehicles
            on vehicles.license_plate = orders.license_plate
        left join locations as pickup_locations
            on pickup_locations.location_id = orders.pickup_location_id
        left join locations as dropoff_locations
            on dropoff_locations.location_id = orders.dropoff_location_id
    )

select * from final
