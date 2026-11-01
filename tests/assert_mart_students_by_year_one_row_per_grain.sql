/* Une seule ligne par annee, tranche d'age, genre et region */
select
    year_path_started,
    age_group,
    gender,
    region,
    count(*) as nb_rows

from {{ ref('mart_students_by_year') }}
group by 1, 2, 3, 4
having count(*) > 1
