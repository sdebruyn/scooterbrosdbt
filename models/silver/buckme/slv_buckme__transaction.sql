with
    transactions as (
        select * from {{ source('buckme', 'transactions') }}
    ),

    final as (
        select
            cast(transaction_id as int) as transaction_id,
            cast(customer_id as int) as customer_id,
            cast(order_line_id as int) as order_line_id,
            cast(nullif(trim(description), '') as varchar(50)) as transaction_description,
            cast(paid_at as datetime2(0)) as paid_at,
            cast(amount as decimal(10, 2)) as amount,
            cast(__ingestion_timestamp__ as datetime2(6)) as ingested_at
        from transactions
    )

select * from final
