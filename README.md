# Autism Insurance Mandates and Behavioral Treatment Dashboard

This repository contains the Shiny dashboard for my MSPH thesis project on state autism insurance mandate generosity and behavioral treatment utilization among privately insured children with autism spectrum disorder (ASD) in the United States.

## Project overview

The dashboard focuses on one policy question: do more generous state autism insurance mandates tend to align with higher behavioral treatment utilization? It uses a state-year mandate generosity panel together with a confidential aggregated state-year-age-group summary derived from the National Survey of Children’s Health (NSCH), 2016–2023.

## Dashboard features

- Interactive U.S. map with a toggle between:
  - mandate generosity
  - behavioral treatment utilization
- Hover tooltips that display:
  - state
  - year
  - mandate generosity score
  - behavioral treatment percentage
  - sample size
- Interactive scatterplot of behavioral treatment utilization by mandate generosity
- Searchable and filterable state-year data table
- Separate Data & Methods tab with dataset description and confidentiality note

## Data sources

### 1) State policy file
`data/state_generosity_scores_2016_2023_fips_v2.csv`

This file contains the state-year autism insurance mandate generosity score used for the dashboard map and scatterplot.

### 2) Behavioral treatment summary file
`data/behavioral_treatment_state_year_summary.csv`

This is a confidential aggregated summary file with one row per state-year-age-group. It is derived from the analytic NSCH dataset and includes:
- state
- year
- age group
- behavioral treatment percentage
- sample size

The child-level analytic dataset is confidential and is not included in this repository.

### Public NSCH source
Child and Adolescent Health Measurement Initiative:  
https://www.childhealthdata.org/learn-about-the-nsch/NSCH

## Folder structure

```text
asd_dashboard_final/
├── app.R
├── dashboard_source_code.Rmd
├── README.md
├── .gitignore
└── data/
    ├── state_generosity_scores_2016_2023_fips_v2.csv
    └── behavioral_treatment_state_year_summary.csv
```

## How to run the dashboard locally

1. Open the project folder in RStudio.
2. Make sure these packages are installed:

```r
install.packages(c("shiny", "plotly", "dplyr", "readr", "DT", "htmltools", "scales"))
```

3. Make sure the `data` folder contains the two required CSV files.
4. Run the app:

```r
shiny::runApp()
```

## Files included for submission

- `app.R` = final Shiny dashboard app
- `dashboard_source_code.Rmd` = source code document
- `README.md` = project overview and run instructions

## Real-world importance

Autism-related behavioral treatment can be intensive and expensive, so policy design may shape whether privately insured children can realistically access care. This dashboard helps families, policymakers, and researchers quickly compare mandate generosity with behavioral treatment use across states and years.
