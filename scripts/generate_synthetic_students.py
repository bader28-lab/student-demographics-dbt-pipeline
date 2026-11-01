"""Generate a synthetic students dataset with the same schema as the original source.

The original file was provided by OpenClassrooms and cannot be published.
This script draws rows from rounded marginal distributions observed during the
project, so the dbt pipeline can be run end to end by anyone. Figures shown in
the README come from the original run on Snowflake, not from this file.
"""
from pathlib import Path

import numpy as np
import pandas as pd

SEED = 42
N_STUDENTS = 4000
OUTPUT = Path(__file__).resolve().parents[1] / "data" / "students_data.csv"

YEARS = [2022, 2023, 2024, 2025]
YEAR_WEIGHTS = [0.36, 0.25, 0.18, 0.21]

# Number of distinct years per student (re-enrolments are legitimate)
N_YEARS = [1, 2, 3, 4]
N_YEARS_WEIGHTS = [0.86, 0.125, 0.0145, 0.0005]

AGE_GROUPS = {
    "20-24 ans": 0.04, "25-29 ans": 0.20, "30-34 ans": 0.26, "35-39 ans": 0.18,
    "40-44 ans": 0.13, "45-49 ans": 0.08, "50-54 ans": 0.06, "55-59 ans": 0.03,
    "60 ans ou plus": 0.02,
}
GENDERS = {"M": 0.50, "F": 0.23, None: 0.27}
REGIONS = {
    "Île-de-France": 0.45, "Auvergne-Rhône-Alpes": 0.09, "Hauts-de-France": 0.065,
    "Nouvelle-Aquitaine": 0.065, "Provence-Alpes-Côte d'Azur": 0.065, "Occitanie": 0.06,
    "Grand Est": 0.055, "Pays de la Loire": 0.035, "Bretagne": 0.03,
    "Centre-Val de Loire": 0.025, "Normandie": 0.025, "Bourgogne-Franche-Comté": 0.017,
    "DROM": 0.013,
}


def draw(rng, mapping, size):
    keys = list(mapping)
    probs = np.array(list(mapping.values()), dtype=float)
    idx = rng.choice(len(keys), size=size, p=probs / probs.sum())
    return [keys[i] for i in idx]


def main():
    rng = np.random.default_rng(SEED)
    ages = draw(rng, AGE_GROUPS, N_STUDENTS)
    genders = draw(rng, GENDERS, N_STUDENTS)
    regions = draw(rng, REGIONS, N_STUDENTS)
    n_years = rng.choice(N_YEARS, size=N_STUDENTS, p=N_YEARS_WEIGHTS)

    rows = []
    for i in range(N_STUDENTS):
        user_id = f"U-{rng.integers(10**17, 10**18):018d}{rng.integers(0, 10)}"
        years = rng.choice(YEARS, size=n_years[i], replace=False, p=YEAR_WEIGHTS)
        # Profile attributes stay constant across a student's enrolments
        for year in sorted(years):
            rows.append({
                "USER_ID": user_id,
                "PATH_CATEGORY_NAME": "Data",
                "AGE_GROUP": ages[i],
                "GENDER": genders[i],
                "REGION": regions[i],
                "YEAR_PATH_STARTED": int(year),
            })

    df = pd.DataFrame(rows)
    OUTPUT.parent.mkdir(parents=True, exist_ok=True)
    df.to_csv(OUTPUT, index=False)
    print(f"{len(df)} rows, {df['USER_ID'].nunique()} students written to {OUTPUT}")


if __name__ == "__main__":
    main()
