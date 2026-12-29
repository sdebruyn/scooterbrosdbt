with
    scooters as (
        select * from {{ ref('cln_app__scooter') }}
    ),

    final as (
        select
            cast(row_number() over (order by scooters.scooter_id) as bigint) as scooter_key,
            scooters.scooter_id,
            scooters.purchase_date,
            year(scooters.purchase_date) as purchase_year,
            scooters.purchase_price,
            scooters.depot
        from scooters
    )

select * from final
