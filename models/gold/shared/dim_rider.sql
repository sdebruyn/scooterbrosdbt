with
    riders as (
        select * from {{ ref('slv_app__rider') }}
    ),

    rider_keys as (
        select * from {{ ref('slv_keys__rider') }}
    ),

    final as (
        select
            rider_keys.durable_key as rider_key,
            riders.rider_id,
            riders.start_date,
            riders.home_zone
        from riders
        inner join rider_keys
            on rider_keys.natural_key = cast(riders.rider_id as varchar(200))
        union all
        select -1, null, null, 'Unknown'
    )

select * from final
