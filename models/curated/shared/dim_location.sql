with
    locations as (
        select * from {{ ref('cln_geo__location') }}
    ),

    final as (
        select
            cast(row_number() over (order by locations.location_id) as bigint) as location_key,
            locations.location_id,
            locations.location_name,
            locations.location_type,
            coalesce(locations.zone, 'Unknown') as zone,
            coalesce(locations.region, 'Unknown') as region
        from locations
        union all
        select -1, null, 'Unknown', 'Unknown', 'Unknown', 'Unknown'
    )

select * from final
