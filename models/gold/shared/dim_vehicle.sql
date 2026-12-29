with
    vehicles as (
        select * from {{ ref('slv_registry__vehicle') }}
    ),

    vehicle_keys as (
        select * from {{ ref('slv_keys__vehicle') }}
    ),

    final as (
        select
            vehicle_keys.durable_key as vehicle_key,
            vehicles.license_plate,
            vehicles.manufacturer,
            vehicles.vehicle_model,
            vehicles.vehicle_class,
            vehicles.vehicle_value
        from vehicles
        inner join vehicle_keys
            on vehicle_keys.natural_key = vehicles.license_plate
        union all
        select -1, null, 'Unknown', 'Unknown', 'Unknown', null
    )

select * from final
