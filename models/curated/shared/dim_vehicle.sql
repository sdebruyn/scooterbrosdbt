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
            vehicles.vehicle_class
        from vehicles
    )

select * from final
