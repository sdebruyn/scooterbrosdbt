with
    scooters as (
        select * from {{ ref('slv_app__scooter') }}
    ),

    scooter_keys as (
        select * from {{ ref('slv_keys__scooter') }}
    ),

    final as (
        select
            scooter_keys.durable_key as scooter_key,
            scooters.scooter_id,
            scooters.purchase_date,
            scooters.purchase_price,
            scooters.depot
        from scooters
        inner join scooter_keys
            on scooter_keys.natural_key = cast(scooters.scooter_id as varchar(200))
        union all
        select -1, null, null, null, 'Unknown'
    )

select * from final
