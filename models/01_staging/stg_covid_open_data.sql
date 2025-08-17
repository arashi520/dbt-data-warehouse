-- models/staging/covid/stg_covid_open_data.sql

-- This file is part of the dbt project for staging COVID-19 data from BigQuery public datasets.
-- It extracts relevant fields from the `bigquery-public-data.covid19_open_data.covid19_open_data` table
-- and filters the data for the date range from January 1, 2020, to December 31, 2023.
-- The output includes various COVID-19 metrics such as new confirmed cases, deaths, vaccinations,
-- and demographic breakdowns by age and gender.       

{{ config(schema='01_staging') }}

with raw as (
    select
        date,
        country_name,
        iso_3166_1_alpha_3,
        new_confirmed,
        new_deceased,
        new_persons_vaccinated,
        new_persons_fully_vaccinated,
        cumulative_confirmed,
        cumulative_deceased,
        cumulative_tested,
        cumulative_persons_vaccinated,
        cumulative_persons_fully_vaccinated,
        population,
        population_male,
        population_female,
        population_age_00_09,
        population_age_10_19,
        population_age_20_29,
        population_age_30_39,
        population_age_40_49,
        population_age_50_59,
        population_age_60_69,
        population_age_70_79,
        population_age_80_and_older,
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
        cumulative_confirmed_age_0,
        cumulative_confirmed_age_1,
        cumulative_confirmed_age_2,
        cumulative_confirmed_age_3,
        cumulative_confirmed_age_4,
        cumulative_confirmed_age_5,
        cumulative_confirmed_age_6,
        cumulative_confirmed_age_7,
        cumulative_confirmed_age_8,
        cumulative_confirmed_age_9,
        new_confirmed_male,
        new_confirmed_female,
        cumulative_confirmed_male,
        cumulative_confirmed_female
    from `bigquery-public-data.covid19_open_data.covid19_open_data`
    where date between '2020-01-01' and '2023-12-31'
)

select * from raw
