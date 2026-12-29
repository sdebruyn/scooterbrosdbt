with
    customers as (
        select * from {{ source('crm', 'customers') }}
    ),

    final as (
        select
            cast(customer_id as int) as customer_id,
            cast(nullif(trim(first_name), '') as varchar(100)) as first_name,
            cast(nullif(trim(last_name), '') as varchar(100)) as last_name,
            cast(updated_at as datetime2(0)) as updated_at,
            cast(__ingestion_timestamp__ as datetime2(6)) as ingested_at
        from customers
    )

select * from final
