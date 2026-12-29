with
    services as (
        select * from {{ ref('cln_app__service') }}
    ),

    final as (
        select
            cast(row_number() over (order by services.service_id) as bigint) as service_key,
            services.service_id,
            services.service_name,
            services.standard_rate
        from services
        union all
        select -1, null, 'Unknown', null
    )

select * from final
