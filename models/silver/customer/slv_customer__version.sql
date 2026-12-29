with
    customers as (
        select * from {{ ref('slv_crm__customer') }}
    ),

    transactions as (
        select * from {{ ref('slv_buckme__transaction') }}
    ),

    premium_purchases as (
        select
            transactions.customer_id,
            cast(transactions.paid_at as date) as premium_start_date
        from transactions
        where transactions.transaction_description = 'Premium'
    ),

    customer_purchases as (
        select
            customers.customer_id,
            customers.first_name,
            customers.last_name,
            premium_purchases.premium_start_date
        from customers
        left join premium_purchases
            on premium_purchases.customer_id = customers.customer_id
    ),

    standard_periods as (
        select
            customer_purchases.*,
            cast(0 as bit) as is_premium,
            cast('1900-01-01' as datetime2(0)) as valid_from,
            cast(coalesce(customer_purchases.premium_start_date, cast('9999-12-31' as date)) as datetime2(0)) as valid_to
        from customer_purchases
    ),

    premium_periods as (
        select
            customer_purchases.*,
            cast(1 as bit) as is_premium,
            cast(customer_purchases.premium_start_date as datetime2(0)) as valid_from,
            cast('9999-12-31' as datetime2(0)) as valid_to
        from customer_purchases
        where customer_purchases.premium_start_date is not null
    ),

    periods as (
        select * from standard_periods
        union all
        select * from premium_periods
    ),

    final as (
        select
            cast(concat(periods.customer_id, '-', cast(periods.is_premium as int)) as varchar(200)) as version_id,
            periods.customer_id,
            periods.first_name,
            periods.last_name,
            periods.is_premium,
            case when periods.is_premium = 1 then periods.premium_start_date end as premium_start_date,
            periods.valid_from,
            periods.valid_to,
            cast(case when periods.valid_to = cast('9999-12-31' as datetime2(0)) then 1 else 0 end as bit) as is_current
        from periods
    )

select * from final
