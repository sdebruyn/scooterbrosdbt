with
    vehicles as (
        select * from {{ ref('cln_registry__vehicle') }}
    ),

    final as (
        select
            cast(row_number() over (order by vehicles.license_plate) as bigint) as vehicle_key,
            vehicles.license_plate,
            vehicles.manufacturer,
            vehicles.vehicle_model,
            vehicles.vehicle_class,
            vehicles.vehicle_value
        from vehicles
        union all
        select -1, null, 'Unknown', 'Unknown', 'Unknown', null
    )

select * from final
