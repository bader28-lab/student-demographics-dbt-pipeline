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
            when age_group in ('60-64 ans', '60 ans ou plus') then '60 ans et plus'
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

    /* OC ne detaille pas au dela de 60 ans : on regroupe les deux classes INSEE pour comparer a meme perimetre */
    select
        year,
        region,
        sexe,
        case
            when age_band_insee in ('60 a 74 ans', '75 ans et plus') then '60 ans et plus'
            else age_band_insee
        end as age_band_insee,
        sum(population) as population

    from {{ ref('stg_insee_population') }}
    group by 1, 2, 3, 4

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