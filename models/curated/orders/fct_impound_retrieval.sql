with
    impound_invoices as (
        select * from {{ ref('cln_vcpd__impound_invoice') }}
    ),

    orders as (
        select * from {{ ref('cln_app__order') }}
    ),

    customers as (
        select * from {{ ref('dim_customer') }}
    ),

    vehicles as (
        select * from {{ ref('dim_vehicle') }}
    ),

    locations as (
        select * from {{ ref('dim_location') }}
    ),

    final as (
        select
            impound_invoices.invoice_number,
            impound_invoices.order_id,
            {{ date_key('impound_invoices.invoice_date') }} as invoice_date_key,
            {{ date_key('impound_invoices.impounded_date') }} as impounded_date_key,
            {{ date_key('impound_invoices.released_date') }} as released_date_key,
            coalesce(customers.customer_key, -1) as customer_key,
            coalesce(vehicles.vehicle_key, -1) as vehicle_key,
            coalesce(locations.location_key, -1) as dropoff_location_key,
            datediff(day, impound_invoices.impounded_date, impound_invoices.released_date) as days_impounded,
            impound_invoices.fine_amount,
            impound_invoices.storage_fee,
            cast(impound_invoices.fine_amount + impound_invoices.storage_fee as decimal(10, 2)) as impound_cost
        from impound_invoices
        left join orders
            on orders.order_id = impound_invoices.order_id
        left join customers
            on customers.customer_id = orders.customer_id
            and customers.valid_from <= orders.requested_at
            and customers.valid_to > orders.requested_at
        left join vehicles
            on vehicles.license_plate = orders.license_plate
        left join locations
            on locations.location_id = orders.dropoff_location_id
    )

select * from final
