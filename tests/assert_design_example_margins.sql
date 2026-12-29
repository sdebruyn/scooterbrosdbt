{{ config(tags=["needs_rows"]) }}

{# The first five orders in the source reproduce the example of the design; a missing order or another margin is a failure. #}
with
    orders as (
        select * from {{ ref('fct_order') }}
    ),

    expected_margins as (
        select
            order_id,
            cast(contribution_margin as decimal(12, 2)) as contribution_margin
        from (values (1001, 60.00), (1002, 130.00), (1003, 269.00), (1004, 55.89), (1005, -335.11)) as example_orders(order_id, contribution_margin)
    ),

    final as (
        select
            expected_margins.order_id,
            expected_margins.contribution_margin as expected_margin,
            orders.contribution_margin as actual_margin
        from expected_margins
        left join orders
            on orders.order_id = expected_margins.order_id
        where orders.order_id is null
            or orders.contribution_margin <> expected_margins.contribution_margin
    )

select * from final
