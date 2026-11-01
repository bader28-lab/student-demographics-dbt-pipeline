with students as (

    select * from {{ ref('stg_students') }}

),

aggregated as (

    select
        year_path_started,
        age_group,
        gender,
        region,
        count(*) as nb_students

    from students
    group by year_path_started, age_group, gender, region

)

select * from aggregated
order by year_path_started, age_group, region