with
    locations as (
        select * from {{ source('geo', 'locations') }}
    ),

    final as (
        select
            cast(location_id as int) as location_id,
            cast(nullif(trim(name), '') as varchar(100)) as location_name,
            cast(nullif(trim(type), '') as varchar(50)) as location_type,
            cast(nullif(trim(zone), '') as varchar(100)) as zone,
            cast(nullif(trim(region), '') as varchar(100)) as region,
            cast(__ingestion_timestamp__ as datetime2(6)) as ingested_at
        from locations
    )

select * from final
