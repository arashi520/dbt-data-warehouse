-- models/intermediate/covid/int_covid_country_metrics.sql
-- Aggregate daily COVID-19 metrics at the country level
-- Adds derived metrics such as per-capita rates and rolling averages

{{ config(schema='02_intermediate') }}


with base as (
    select
        date,
        country_name,
        iso_3166_1_alpha_3,
        population,
        new_confirmed,
        new_deceased,
        new_persons_vaccinated,
        new_persons_fully_vaccinated,
        cumulative_confirmed,
        cumulative_deceased,
        cumulative_persons_vaccinated,
        cumulative_persons_fully_vaccinated
    from {{ ref('stg_covid_open_data') }}
),

-- calculate per 100k population rates
normalized as (
    select
        date,
        country_name,
        iso_3166_1_alpha_3,
        population,
        new_confirmed,
        new_deceased,
        new_persons_vaccinated,
        new_persons_fully_vaccinated,
        cumulative_confirmed,
        cumulative_deceased,
        cumulative_persons_vaccinated,
        cumulative_persons_fully_vaccinated,
        (new_confirmed * 100000.0 / nullif(population,0)) as cases_per_100k,
        (new_deceased * 100000.0 / nullif(population,0)) as deaths_per_100k,
        (new_persons_vaccinated * 100000.0 / nullif(population,0)) as vax_rate_daily_per_100k
    from base
),

-- add 7-day rolling averages
with_rolling as (
    select
        country_name,
        iso_3166_1_alpha_3,
        date,
        population,
        cumulative_confirmed,
        cumulative_deceased,
        cumulative_persons_vaccinated,
        cumulative_persons_fully_vaccinated,
        avg(cases_per_100k) over (partition by iso_3166_1_alpha_3 order by date rows between 6 preceding and current row) as cases_per_100k_7d_avg,
        avg(deaths_per_100k) over (partition by iso_3166_1_alpha_3 order by date rows between 6 preceding and current row) as deaths_per_100k_7d_avg,
        avg(vax_rate_daily_per_100k) over (partition by iso_3166_1_alpha_3 order by date rows between 6 preceding and current row) as vax_rate_daily_7d_avg
    from normalized
)

select * from with_rolling
