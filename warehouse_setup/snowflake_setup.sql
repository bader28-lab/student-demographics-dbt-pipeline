/* P8 : Analyse socio-demographique des etudiants Data - Setup Snowflake */
/* Projet OpenClassrooms 1040 - Bader B. */
/* Date : aout 2026 */

/* Etape 1 : creation du warehouse et des databases */
create warehouse transforming;
create database raw;
create database analytics;

/* Etape 2 : schema pour les donnees brutes internes (OpenClassrooms) */
create schema raw.openclassrooms;

/* Etape 3 : table brute recevant le CSV etudiants */
create table raw.openclassrooms.students_data
(
    user_id varchar,
    path_category_name varchar,
    age_group varchar,
    gender varchar,
    region varchar,
    year_path_started integer
);

/* Chargement des donnees : realise via l'interface Snowflake (Load Data) */
/* Fichier source : students_data.csv (fourni par OpenClassrooms, non publie) */
/* Resultat : 4647 lignes chargees dans raw.openclassrooms.students_data */

/* Etape 4 : schema pour les donnees externes INSEE (enrichissement) */
create schema raw.insee;

/* Etape 5 : schemas de destination pour les transformations DBT */
create schema analytics.staging;
create schema analytics.marts;
