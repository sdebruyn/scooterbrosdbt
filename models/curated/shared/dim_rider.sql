with
    riders as (
        select * from {{ ref('cln_app__rider') }}
    ),

    final as (
        select
            cast(row_number() over (order by riders.rider_id) as bigint) as rider_key,
            riders.rider_id,
            riders.start_date,
            riders.home_zone
        from riders
        union all
        select -1, null, null, 'Unknown'
    )

select * from final
