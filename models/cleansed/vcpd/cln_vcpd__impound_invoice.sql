with
    impound_invoices as (
        select * from {{ source('vcpd', 'impound_invoices') }}
    ),

    final as (
        select
            cast(nullif(trim(invoice_number), '') as varchar(50)) as invoice_number,
            cast(order_id as int) as order_id,
            cast(impounded_on as date) as impounded_date,
            cast(released_on as date) as released_date,
            cast(fine as decimal(10, 2)) as fine_amount,
            cast(storage_fee as decimal(10, 2)) as storage_fee
        from impound_invoices
    )

select * from final
