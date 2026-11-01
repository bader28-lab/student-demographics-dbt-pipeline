with source as (

    select * from {{ source('insee', 'population_region') }}

),

final as (

    select
        year as year,
        region as region,
        sexe as sexe,
        age_band_insee as age_band_insee,
        population as population

    from source

)

select * from final
