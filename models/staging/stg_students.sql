with source as (

    select * from {{ source('openclassrooms', 'students_data') }}

),

final as (

    select
        user_id || '-' || year_path_started as inscription_id,
        user_id,
        age_group,
        coalesce(gender, 'Non declare') as gender,
        region,
        year_path_started

    from source

)

select * from final