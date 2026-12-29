with
    services as (
        select * from {{ source('app', 'services') }}
    ),

    final as (
        select
            cast(service_id as int) as service_id,
            cast(nullif(trim(name), '') as varchar(50)) as service_name
        from services
    )

select * from final
