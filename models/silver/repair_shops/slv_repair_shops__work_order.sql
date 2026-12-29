with
    repair_work_orders as (
        select * from {{ source('repair_shops', 'repair_work_orders') }}
    ),

    final as (
        select
            cast(work_order_id as int) as work_order_id,
            cast(nullif(trim(repair_shop), '') as varchar(100)) as repair_shop_name,
            cast(nullif(trim(shop_zone), '') as varchar(100)) as repair_shop_zone,
            cast(nullif(trim(specialization), '') as varchar(100)) as specialization,
            cast(order_id as int) as order_id,
            cast(scooter_id as int) as scooter_id,
            cast(nullif(trim(description), '') as varchar(200)) as work_description,
            cast(received_on as date) as received_date,
            cast(completed_on as date) as completed_date,
            cast(nullif(trim(invoice_number), '') as varchar(50)) as invoice_number,
            cast(invoice_amount as decimal(10, 2)) as invoice_amount,
            cast(__ingestion_timestamp__ as datetime2(6)) as ingested_at
        from repair_work_orders
    )

select * from final
