with
    customer_versions as (
        select * from {{ ref('base_customer__version') }}
    ),

    final as (
        select
            cast(row_number() over (order by customer_versions.customer_id, customer_versions.valid_from) as bigint) as customer_key,
            customer_versions.customer_id,
            cast(concat_ws(' ', customer_versions.first_name, customer_versions.last_name) as varchar(201)) as customer_name,
            customer_versions.first_name,
            customer_versions.last_name,
            customer_versions.is_premium,
            customer_versions.premium_start_date,
            customer_versions.valid_from,
            customer_versions.valid_to,
            customer_versions.is_current
        from customer_versions
        union all
        select -1, null, 'Unknown', null, null, cast(0 as bit), null, cast('1900-01-01' as datetime2(0)), cast('9999-12-31' as datetime2(0)), cast(0 as bit)
    )

select * from final
