with
    scooters as (
        select * from {{ ref('cln_app__scooter') }}
    ),

    final as (
        select
            cast(row_number() over (order by scooters.scooter_id) as bigint) as scooter_key,
            scooters.scooter_id,
            scooters.purchase_date,
            scooters.purchase_price,
            scooters.depot
        from scooters
        union all
        select -1, null, null, null, 'Unknown'
    )

select * from final
