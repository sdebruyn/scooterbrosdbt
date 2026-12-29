with
    orders as (
        select * from {{ source('app', 'orders') }}
    ),

    final as (
        select
            cast(order_id as int) as order_id,
            cast(customer_id as int) as customer_id,
            cast(nullif(trim(license_plate), '') as varchar(20)) as license_plate,
            cast(nullif(trim(status), '') as varchar(20)) as order_status,
            cast(requested_at as datetime2(0)) as requested_at,
            cast(delivered_at as datetime2(0)) as delivered_at,
            cast(returned_at as datetime2(0)) as returned_at,
            cast(nullif(trim(cast(pickup_location_id as varchar(20))), '') as int) as pickup_location_id,
            cast(dropoff_location_id as int) as dropoff_location_id,
            cast(__ingestion_timestamp__ as datetime2(6)) as ingested_at
        from orders
    )

select * from final
