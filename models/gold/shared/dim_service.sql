with
    services as (
        select * from {{ ref('slv_app__service') }}
    ),

    service_keys as (
        select * from {{ ref('slv_keys__service') }}
    ),

    final as (
        select
            service_keys.durable_key as service_key,
            services.service_id,
            services.service_name,
            services.standard_rate
        from services
        inner join service_keys
            on service_keys.natural_key = cast(services.service_id as varchar(200))
        union all
        select -1, null, 'Unknown', null
    )

select * from final
