with
    services as (
        select * from {{ source('app', 'services') }}
    ),

    final as (
        select
            cast(service_id as int) as service_id,
            cast(nullif(trim(name), '') as varchar(50)) as service_name,
            cast(standard_rate as decimal(10, 2)) as standard_rate,
            cast(__ingestion_timestamp__ as datetime2(6)) as ingested_at
        from services
    )

select * from final
