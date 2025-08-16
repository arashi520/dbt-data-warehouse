-- models/staging/covid/stg_covid_us_states.sql
with raw as (
    select
        date,
        state,
        county_name,
        confirmed_cases as total_cases,
        deaths as total_deaths
    from `bigquery-public-data.covid19_usafacts.summary`
    where date between '2020-01-01' and '2023-12-31'
)

select * from raw
