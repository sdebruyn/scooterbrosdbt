with
    customer_versions as (
        select * from {{ ref('slv_customer__version') }}
    ),

    customer_version_keys as (
        select * from {{ ref('slv_keys__customer_version') }}
    ),

    customer_keys as (
        select * from {{ ref('slv_keys__customer') }}
    ),

    final as (
        select
            customer_version_keys.durable_key as customer_key,
            customer_keys.durable_key as customer_durable_key,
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
        inner join customer_version_keys
            on customer_version_keys.natural_key = customer_versions.version_id
        inner join customer_keys
            on customer_keys.natural_key = cast(customer_versions.customer_id as varchar(200))
        union all
        select -1, -1, null, 'Unknown', null, null, cast(0 as bit), null, cast('1900-01-01' as datetime2(0)), cast('9999-12-31' as datetime2(0)), cast(0 as bit)
    )

select * from final
