with
    vehicles as (
        select * from {{ source('registry', 'vehicles') }}
    ),

    final as (
        select
            cast(nullif(trim(license_plate), '') as varchar(20)) as license_plate,
            cast(nullif(trim(manufacturer), '') as varchar(100)) as manufacturer,
            cast(nullif(trim(model), '') as varchar(100)) as vehicle_model,
            cast(nullif(trim(class), '') as varchar(50)) as vehicle_class,
            cast(value as decimal(12, 2)) as vehicle_value,
            cast(__ingestion_timestamp__ as datetime2(6)) as ingested_at
        from vehicles
    )

select * from final
