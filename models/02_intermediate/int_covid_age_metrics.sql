-- Explodes age-banded columns into long form and computes per-capita & 7d averages
-- Depends on: stg_covid_open_data

{{ config(schema='02_intermediate') }}

with base as (
  select
    date,
    country_name,
    iso_3166_1_alpha_3,
    population,
    -- age-band populations
    population_age_00_09,
    population_age_10_19,
    population_age_20_29,
    population_age_30_39,
    population_age_40_49,
    population_age_50_59,
    population_age_60_69,
    population_age_70_79,
    population_age_80_and_older,
    -- new cases by age index 0..9
    new_confirmed_age_0,
    new_confirmed_age_1,
    new_confirmed_age_2,
    new_confirmed_age_3,
    new_confirmed_age_4,
    new_confirmed_age_5,
    new_confirmed_age_6,
    new_confirmed_age_7,
    new_confirmed_age_8,
    new_confirmed_age_9,
    -- cumulative cases by age index 0..9
    cumulative_confirmed_age_0,
    cumulative_confirmed_age_1,
    cumulative_confirmed_age_2,
    cumulative_confirmed_age_3,
    cumulative_confirmed_age_4,
    cumulative_confirmed_age_5,
    cumulative_confirmed_age_6,
    cumulative_confirmed_age_7,
    cumulative_confirmed_age_8,
    cumulative_confirmed_age_9
  from {{ ref('stg_covid_open_data') }}
),

-- Map age index -> label and pluck the correct columns using arrays of structs.
long_age as (
  select
    date,
    country_name,
    iso_3166_1_alpha_3,
    age_group,
    age_index,
    -- population for the age group
    SAFE_CAST(population_age AS INT64) as age_population,
    -- daily & cumulative cases for the age group
    SAFE_CAST(new_confirmed_age AS INT64) as new_cases_age,
    SAFE_CAST(cumulative_confirmed_age AS INT64) as cumulative_cases_age
  from base, UNNEST([
    STRUCT(0 as age_index, '0-9'   as age_group,
           population_age_00_09 as population_age,
           new_confirmed_age_0 as new_confirmed_age,
           cumulative_confirmed_age_0 as cumulative_confirmed_age),
    STRUCT(1, '10-19', population_age_10_19, new_confirmed_age_1, cumulative_confirmed_age_1),
    STRUCT(2, '20-29', population_age_20_29, new_confirmed_age_2, cumulative_confirmed_age_2),
    STRUCT(3, '30-39', population_age_30_39, new_confirmed_age_3, cumulative_confirmed_age_3),
    STRUCT(4, '40-49', population_age_40_49, new_confirmed_age_4, cumulative_confirmed_age_4),
    STRUCT(5, '50-59', population_age_50_59, new_confirmed_age_5, cumulative_confirmed_age_5),
    STRUCT(6, '60-69', population_age_60_69, new_confirmed_age_6, cumulative_confirmed_age_6),
    STRUCT(7, '70-79', population_age_70_79, new_confirmed_age_7, cumulative_confirmed_age_7),
    STRUCT(8, '80+',   population_age_80_and_older, new_confirmed_age_8, cumulative_confirmed_age_8),
    -- Note: some sources include a 9th bucket; keep it to align with staging if present.
    STRUCT(9, 'Unspecified/Other', NULL, new_confirmed_age_9, cumulative_confirmed_age_9)
  ])
  WHERE age_index <= 9
),

normalized as (
  select
    date,
    country_name,
    iso_3166_1_alpha_3,
    age_group,
    age_index,
    age_population,
    new_cases_age,
    cumulative_cases_age,
    SAFE_DIVIDE(new_cases_age * 100000.0, NULLIF(age_population, 0)) as new_cases_per_100k_age
  from long_age
),

with_rolling as (
  select
    country_name,
    iso_3166_1_alpha_3,
    age_group,
    age_index,
    date,
    age_population,
    new_cases_age,
    cumulative_cases_age,
    new_cases_per_100k_age,
    avg(new_cases_per_100k_age) over (
      partition by iso_3166_1_alpha_3, age_group
      order by date
      rows between 6 preceding and current row
    ) as new_cases_per_100k_age_7d_avg
  from normalized
)

select * from with_rolling
