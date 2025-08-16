-- models/marts/covid/mart_state_latest_metrics.sql
with ranked as (
    select *,
           row_number() over (partition by state order by date desc) as row_num
    from {{ ref('stg_covid_us_states') }}
)

select
    state,
    date as latest_date,
    total_cases,
    total_deaths
from ranked
where row_num = 1
