with
    locations as (
        select * from {{ ref('slv_geo__location') }}
    ),

    location_keys as (
        select * from {{ ref('slv_keys__location') }}
    ),

    final as (
        select
            location_keys.durable_key as location_key,
            locations.location_id,
            locations.location_name,
            locations.location_type,
            coalesce(locations.zone, 'Unknown') as zone,
            locations.region
        from locations
        inner join location_keys
            on location_keys.natural_key = cast(locations.location_id as varchar(200))
        union all
        select -1, null, 'Unknown', 'Unknown', 'Unknown', 'Unknown'
    )

select * from final
