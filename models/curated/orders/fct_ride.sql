with
    rides as (
        select * from {{ ref('cln_app__ride') }}
    ),

    orders as (
        select * from {{ ref('cln_app__order') }}
    ),

    riders as (
        select * from {{ ref('dim_rider') }}
    ),

    scooters as (
        select * from {{ ref('dim_scooter') }}
    ),

    locations as (
        select * from {{ ref('dim_location') }}
    ),

    final as (
        select
            rides.ride_id,
            rides.order_id,
            {{ date_key('rides.departed_at') }} as departed_date_key,
            riders.rider_key,
            scooters.scooter_key,
            locations.location_key as dropoff_location_key,
            datediff(minute, rides.departed_at, rides.arrived_at) as duration_minutes,
            rides.distance_km,
            rides.rider_fee,
            {{ per_km('rides.rider_fee', 'rides.distance_km') }} as rider_fee_per_km,
            cast(round(rides.distance_km * {{ var('scooter_cost_per_km') }}, 2) as decimal(10, 2)) as scooter_cost,
            rides.fuel_cost
        from rides
        left join orders
            on orders.order_id = rides.order_id
        left join riders
            on riders.rider_id = rides.rider_id
        left join scooters
            on scooters.scooter_id = rides.scooter_id
        left join locations
            on locations.location_id = orders.dropoff_location_id
    )

select * from final
