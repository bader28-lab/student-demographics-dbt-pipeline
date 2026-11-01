/* Une seule ligne par annee, region, sexe et classe d'age : la jointure INSEE ne doit pas dupliquer */
select
    year_path_started,
    region,
    sexe,
    age_band_insee,
    count(*) as nb_rows

from {{ ref('mart_comparaison_insee') }}
group by 1, 2, 3, 4
having count(*) > 1
