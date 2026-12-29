with
    order_lines as (
        select * from {{ ref('cln_app__order_line') }}
    ),

    orders as (
        select * from {{ ref('cln_app__order') }}
    ),

    transactions as (
        select * from {{ ref('cln_buckme__transaction') }}
    ),

    premium_purchases as (
        select
            transactions.customer_id,
            cast(transactions.paid_at as date) as premium_start_date,
            transactions.amount as premium_amount
        from transactions
        where transactions.transaction_description = 'Premium'
    ),

    {# A free turn covers the whole order, so every line of the order has the flag. #}
    premium_orders as (
        select
            order_lines.order_id
        from order_lines
        where order_lines.is_premium_use = 1
        group by order_lines.order_id
    ),

    premium_uses as (
        select
            premium_orders.order_id,
            orders.customer_id,
            premium_purchases.premium_start_date,
            premium_purchases.premium_amount,
            orders.requested_at,
            cast(orders.requested_at as date) as used_date,
            datediff(day, premium_purchases.premium_start_date, orders.requested_at) as days_since_start
        from premium_orders
        left join orders
            on orders.order_id = premium_orders.order_id
        left join premium_purchases
            on premium_purchases.customer_id = orders.customer_id
    ),

    {# Rounding the running total instead of the difference makes the turns of a customer add up to the cent. #}
    running_totals as (
        select
            premium_uses.*,
            cast(round(
                premium_uses.premium_amount * least(greatest(premium_uses.days_since_start, 0), {{ var('premium_term_days') }}) / {{ var('premium_term_days') }},
                2
            ) as decimal(10, 2)) as earned_to_date
        from premium_uses
    ),

    final as (
        select
            running_totals.order_id,
            running_totals.customer_id,
            running_totals.premium_start_date,
            running_totals.premium_amount,
            running_totals.used_date,
            running_totals.earned_to_date,
            cast(running_totals.earned_to_date - lag(running_totals.earned_to_date, 1, 0) over (
                partition by running_totals.customer_id
                order by running_totals.requested_at, running_totals.order_id
            ) as decimal(10, 2)) as accrued_revenue
        from running_totals
    )

select * from final
