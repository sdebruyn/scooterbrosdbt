with
    rides as (
        select * from {{ source('app', 'rides') }}
    ),

    final as (
        select
            cast(ride_id as int) as ride_id,
            cast(order_id as int) as order_id,
            cast(rider_id as int) as rider_id,
            cast(scooter_id as int) as scooter_id,
            cast(departed_at as datetime2(0)) as departed_at,
            cast(arrived_at as datetime2(0)) as arrived_at,
            cast(distance_km as decimal(6, 2)) as distance_km,
            cast(rider_fee as decimal(10, 2)) as rider_fee,
            cast(fuel_cost as decimal(10, 2)) as fuel_cost,
            cast(__ingestion_timestamp__ as datetime2(6)) as ingested_at
        from rides
    )

select * from final
