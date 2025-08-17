-- models/marts/covid/mart_covid_country_summary.sql
-- Country-level summary metrics for business analysis

{{ config(schema='03_marts') }}


with metrics as (
    select * from {{ ref('int_covid_country_metrics') }}
),

summary as (
    select
        country_name,
        iso_3166_1_alpha_3,
        max(population) as population,
        max(cumulative_confirmed) as total_cases,
        max(cumulative_deceased) as total_deaths,
        max(cumulative_persons_vaccinated) as total_vaccinated,
        max(cumulative_persons_fully_vaccinated) as total_fully_vaccinated,
        avg(cases_per_100k_7d_avg) as avg_cases_per_100k_7d,
        avg(deaths_per_100k_7d_avg) as avg_deaths_per_100k_7d
    from metrics
    group by country_name, iso_3166_1_alpha_3
)

select * from summary
