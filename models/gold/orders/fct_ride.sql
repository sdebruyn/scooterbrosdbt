with
    rides as (
        select * from {{ ref('slv_app__ride') }}
    ),

    orders as (
        select * from {{ ref('slv_app__order') }}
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
            coalesce(riders.rider_key, -1) as rider_key,
            coalesce(scooters.scooter_key, -1) as scooter_key,
            coalesce(pickup_locations.location_key, -1) as pickup_location_key,
            coalesce(dropoff_locations.location_key, -1) as dropoff_location_key,
            rides.departed_at,
            rides.arrived_at,
            datediff(minute, rides.departed_at, rides.arrived_at) as duration_minutes,
            rides.distance_km,
            rides.rider_fee,
            cast(round(rides.distance_km * {{ var('scooter_cost_per_km') }}, 2) as decimal(10, 2)) as scooter_cost,
            rides.fuel_cost
        from rides
        left join orders
            on orders.order_id = rides.order_id
        left join riders
            on riders.rider_id = rides.rider_id
        left join scooters
            on scooters.scooter_id = rides.scooter_id
        left join locations as pickup_locations
            on pickup_locations.location_id = orders.pickup_location_id
        left join locations as dropoff_locations
            on dropoff_locations.location_id = orders.dropoff_location_id
    )

select * from final
