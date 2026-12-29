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
            datepart(quarter, days.calendar_date) as quarter,
            month(days.calendar_date) as month,
            cast(datename(month, days.calendar_date) as varchar(10)) as month_name,
            cast(convert(char(7), days.calendar_date, 126) as varchar(7)) as year_month,
            cast(concat(left(datename(month, days.calendar_date), 3), ' ', year(days.calendar_date)) as varchar(8)) as month_label,
            cast(concat(year(days.calendar_date), ' Q', datepart(quarter, days.calendar_date)) as varchar(7)) as quarter_label,
            {# An ISO week belongs to one year. Moving the date towards week 26 leaves that year unambiguous. #}
            year(dateadd(day, 26 - datepart(iso_week, days.calendar_date), days.calendar_date)) as iso_year,
            datepart(iso_week, days.calendar_date) as iso_week,
            cast(datename(weekday, days.calendar_date) as varchar(10)) as weekday_name,
            cast(case when datename(weekday, days.calendar_date) in ('Saturday', 'Sunday') then 1 else 0 end as bit) as is_weekend
        from days
        union all
        select -1, null, null, null, null, 'Unknown', 'Unknown', 'Unknown', 'Unknown', null, null, 'Unknown', cast(0 as bit)
    )

select * from final
