with
    scooters as (
        select * from {{ source('app', 'scooters') }}
    ),

    final as (
        select
            cast(scooter_id as int) as scooter_id,
            cast(purchase_date as date) as purchase_date,
            cast(purchase_price as decimal(10, 2)) as purchase_price,
            cast(nullif(trim(depot), '') as varchar(100)) as depot,
            cast(__ingestion_timestamp__ as datetime2(6)) as ingested_at
        from scooters
    )

select * from final
