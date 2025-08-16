-- models/marts/covid/mart_state_daily_metrics.sql
with base as (
    select *
    from {{ ref('stg_covid_us_states') }}
),

with_diff as (
    select
        state,
        date,
        total_cases,
        total_deaths,
        total_cases - lag(total_cases) over (partition by state order by date) as new_cases,
        total_deaths - lag(total_deaths) over (partition by state order by date) as new_deaths
    from base
)

select * from with_diff
