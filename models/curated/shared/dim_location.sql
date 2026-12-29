with
    locations as (
        select * from {{ ref('cln_geo__location') }}
    ),

    final as (
        select
            cast(row_number() over (order by locations.location_id) as bigint) as location_key,
            locations.location_id,
            locations.location_name,
            locations.zone,
            locations.region
        from locations
    )

select * from final
