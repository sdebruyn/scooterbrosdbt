{%- set calendar_start -%} cast('{{ var("calendar_start_date") }}' as date) {%- endset -%}
{%- set calendar_end -%} cast('{{ var("calendar_end_date") }}' as date) {%- endset -%}
with
    day_numbers as (
        select
            cast(value as int) as day_number
        from generate_series(0, datediff(day, {{ calendar_start }}, {{ calendar_end }}))
    ),

    days as (
        select
            dateadd(day, day_numbers.day_number, {{ calendar_start }}) as calendar_date
        from day_numbers
    ),

    final as (
        select
            {{ date_key('days.calendar_date') }} as date_key,
            days.calendar_date,
            year(days.calendar_date) as year,
            cast(convert(char(7), days.calendar_date, 126) as varchar(7)) as year_month,
            cast(concat(left(datename(month, days.calendar_date), 3), ' ', year(days.calendar_date)) as varchar(8)) as month_label,
            cast(concat(year(days.calendar_date), ' Q', datepart(quarter, days.calendar_date)) as varchar(7)) as quarter_label
        from days
        union all
        select -1, null, null, 'Unknown', 'Unknown', 'Unknown'
    )

select * from final
