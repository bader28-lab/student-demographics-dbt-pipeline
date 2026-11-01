# 🎓 Student Demographics: a tested dbt Pipeline

**How has the profile of data students changed between 2022 and 2025, and how does it compare with the French population?** A dbt pipeline (raw → staging → marts) with data quality tests, GDPR safeguards and an INSEE enrichment, originally built on Snowflake and now runnable locally with DuckDB.

![dbt lineage on dbt Platform](images/lineage_dbt_platform.png)

Project 8 of the OpenClassrooms Data Analyst program · Deliverables (presentation, model descriptions) are in French.

## 📋 Business context

The Lead Data Analyst of an online education company (case study) wants a reliable view of who enrolls in its data programs. She asks for:

1. A **dbt pipeline** that checks data quality and GDPR compliance before any analysis.
2. **Analysis tables** on the evolution of enrollments by year, age, gender and region.
3. A **comparison with public INSEE data**, to see which groups are over or under represented.

## 🎯 Key results

Figures from the original run on Snowflake (4,647 enrollment rows, 2022 to 2025).

- **A grain error caught before delivery.** 568 students appear on several rows. A first version treated them as duplicates and kept one row per student, which undercounted recent years by up to 25% (932 instead of 1,150 enrollments in 2023). The audit showed they were legitimate re-enrollments: one row per year, with consistent attributes. The grain became one row per student and per year, enforced by a tested `inscription_id` key.
- **Enrollments halved, then recovered.** From 1,696 in 2022 to 850 in 2024 (**-50%**), then 951 in 2025 (**+12%**).
- **A stable 2:1 gender gap**, while undeclared gender dropped from **42% to 7%** of enrollments thanks to better data collection.
- **Île-de-France is over represented by a factor of 1.9**: 40.6% of 2025 enrollments for 21.3% of the French population.

![Regional weight: French population vs enrollments, 2025](images/regional_representation_2025.png)

## 📁 Data

| Source | Content | Published here |
|---|---|---|
| Enrollment export (case study data) | One row per enrollment: pseudonymized ID, age group, gender, region, start year | ❌ Replaced by a synthetic dataset with the same schema |
| [INSEE population estimates](https://www.insee.fr/fr/statistiques/1893198) | Population by region, sex and age band, 2022 to 2025 | ✅ `data/insee_population_region.csv` |

The original enrollment file cannot be shared. `scripts/generate_synthetic_students.py` generates 4,622 fictional enrollments from rounded distributions, with re-enrollments and consistent profiles across years, so the pipeline runs end to end. Results computed on this file are illustrative only.

## 🔬 Approach

### Architecture

```
sources (raw)                    staging                      marts
openclassrooms.students_data ──► stg_students ──────────────► mart_students_by_year
                                       │
                                       └────────────────────► mart_comparaison_insee
insee.population_region ───────► stg_insee_population ───────┘
```

### Methodological choices

| Decision | Why |
|---|---|
| Grain = one row per student and per year | The analysis measures enrollments over time. Deduplicating on the student ID alone would erase re-enrollments and bias the trend downwards |
| Missing gender recoded as `Non declare` | Dropping 27% of rows would distort age and region analyses. Gender is declarative: missing values are kept as a choice not to disclose, never inferred |
| Constant column dropped in staging | `PATH_CATEGORY_NAME` has a single value, it carries no information |
| INSEE age bands regrouped to match the source | The source stops at "60 and over", so INSEE "60 to 74" and "75 and over" are summed to compare like with like |
| `Non declare` rows kept in the INSEE mart, flagged by `has_insee_match` | INSEE only publishes male and female figures. Keeping the rows keeps totals right, and the flag tells users to filter before computing a ratio |
| Marts only read staging models | Sources are cleaned and renamed once, in one place |

### Data quality tests (17)

- **Keys and completeness:** `unique` and `not_null` on `inscription_id`, `not_null` on every key column.
- **Grain of each mart:** singular tests in `tests/` check there is exactly one row per combination of dimensions, so a join can never silently duplicate rows.
- **Join integrity:** `population_insee` must be filled for every male or female row. If a region name changes on one side, the test fails instead of leaving a gap in the dashboard.
- **Controlled recoding:** `accepted_values` on the common age band, so an unexpected source value cannot fall into a catch-all bucket unnoticed.

![dbt tests on dbt Platform at delivery](images/tests_dbt_platform.png)

### After delivery

The project was delivered on dbt Platform and Snowflake with 11 tests. When the trials expired, I moved it to DuckDB and reviewed my own code. The commit history shows each change: explicit column renaming in staging, a staging model for INSEE, the 60+ age band fix, the `has_insee_match` flag, grain tests, and the removal of an `order by` from a mart.

## 🔒 GDPR

- **No direct identifiers:** no name or email, only a pseudonymized technical ID.
- **Gender treated as sensitive:** missing values are never reconstructed.
- **Aggregated outputs only:** marts contain counts by combination of dimensions, never individual rows.
- **Public, already aggregated INSEE data:** no re-identification risk.
- **Nothing from the original dataset is published** in this repository.

## 🎓 Skills

- Design a layered dbt project (sources, staging, marts) and document it in YAML
- Audit the grain of a dataset before aggregating, and quantify the impact of getting it wrong
- Write generic and singular dbt tests that protect keys, joins and recodings
- Enrich internal data with public data and align their granularity
- Apply GDPR principles: minimization, pseudonymization, aggregation
- Make a cloud project reproducible locally

## 🛠️ Tech stack

| Tool | Use |
|---|---|
| dbt Core 1.x | Transformations, tests, documentation |
| Snowflake + dbt Platform | Original warehouse and development environment |
| DuckDB (dbt-duckdb) | Local warehouse for reproduction |
| SQL | Models and tests |
| Python, pandas, NumPy | Synthetic data generation |
| Plotly | Charts of the original analysis |

## 🗂️ Repository structure

```
├── models/
│   ├── staging/            stg_students, stg_insee_population
│   ├── marts/              mart_students_by_year, mart_comparaison_insee
│   ├── sources.yml         Source declarations (read from data/ with DuckDB)
│   └── schema.yml          Model and column docs, generic tests
├── tests/                  Singular tests on the grain of each mart
├── data/                   INSEE file and synthetic enrollments
├── scripts/                Synthetic data generator
├── warehouse_setup/        Original Snowflake setup script
├── images/                 Screenshots and charts used in this README
├── dbt_project.yml
├── profiles.yml            Local DuckDB profile
└── requirements.txt
```

## ▶️ How to reproduce

```bash
python -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt
python scripts/generate_synthetic_students.py   # optional, the file is already in data/
dbt build                                       # 4 models, 17 tests
dbt docs generate && dbt docs serve
```

## ⚠️ Limitations

- **Enrollments only:** no data on completion or success, so the analysis says who enrolls, not who graduates.
- **Coarse INSEE age bands:** comparisons are limited to 20 to 39, 40 to 59 and 60 and over.
- **High undeclared gender in early years** (42% in 2022) weakens gender comparisons for that period.
- **Synthetic data in this repository:** it reproduces the structure, not the real results.
- **The delivered presentation predates the 60+ fix,** so its senior comparison slightly overstates their representation.

## 👤 Author

**Bader B.**, Data Analyst in training at OpenClassrooms
