-- Business-friendly rollups by country and age group
{{ config(schema='03_marts') }}

with age_metrics as (
  select * from {{ ref('int_covid_age_metrics') }}
),

ranked as (
  select
    country_name,
    iso_3166_1_alpha_3,
    age_group,
    max(age_population) as age_population,
    max(cumulative_cases_age) as total_cases_age,
    avg(new_cases_per_100k_age_7d_avg) as avg_7d_cases_per_100k_age,
    max(new_cases_per_100k_age_7d_avg) as peak_7d_cases_per_100k_age,
    ARRAY_AGG(date ORDER BY new_cases_per_100k_age_7d_avg DESC, date DESC LIMIT 1)[OFFSET(0)] as peak_7d_cases_peak_date
  from age_metrics
  group by country_name, iso_3166_1_alpha_3, age_group
)

select * from ranked
