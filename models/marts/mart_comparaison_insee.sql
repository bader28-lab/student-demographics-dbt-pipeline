with students as (

    select * from {{ ref('stg_students') }}

),

students_recoded as (

    select
        year_path_started,
        region,
        case
            when gender = 'M' then 'M'
            when gender = 'F' then 'F'
            else 'Non declare'
        end as sexe,
        case
            when age_group in ('20-24 ans', '25-29 ans', '30-34 ans', '35-39 ans') then '20 a 39 ans'
            when age_group in ('40-44 ans', '45-49 ans', '50-54 ans', '55-59 ans') then '40 a 59 ans'
            when age_group in ('60-64 ans', '60 ans ou plus') then '60 a 74 ans'
            else 'Autre'
        end as age_band_insee

    from students

),

students_agg as (

    select
        year_path_started,
        region,
        sexe,
        age_band_insee,
        count(*) as nb_students

    from students_recoded
    group by year_path_started, region, sexe, age_band_insee

),

insee_pop as (

    select
        year,
        region,
        sexe,
        age_band_insee,
        population

    from {{ source('insee', 'population_region') }}

),

final as (

    select
        s.year_path_started,
        s.region,
        s.sexe,
        s.age_band_insee,
        s.nb_students,
        i.population as population_insee,
        i.population is not null as has_insee_match

    from students_agg s
    left join insee_pop i
        on s.year_path_started = i.year
        and s.region = i.region
        and s.sexe = i.sexe
        and s.age_band_insee = i.age_band_insee

)

select * from final