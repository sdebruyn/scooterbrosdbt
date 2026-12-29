with
    locations as (
        select * from {{ source('geo', 'locations') }}
    ),

    final as (
        select
            cast(location_id as int) as location_id,
            cast(nullif(trim(name), '') as varchar(100)) as location_name,
            cast(nullif(trim(zone), '') as varchar(100)) as zone,
            cast(nullif(trim(region), '') as varchar(100)) as region
        from locations
    )

select * from final
