with
    riders as (
        select * from {{ source('app', 'riders') }}
    ),

    final as (
        select
            cast(rider_id as int) as rider_id,
            cast(start_date as date) as start_date,
            cast(nullif(trim(zone), '') as varchar(100)) as home_zone,
            cast(__ingestion_timestamp__ as datetime2(6)) as ingested_at
        from riders
    )

select * from final
