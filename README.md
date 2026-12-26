# Hospital Patient Records Analysis

End-to-end data analysis project: cleaning with pandas, querying with MySQL, and an interactive Power BI dashboard.

## Dataset
[Hospital Patient Records](https://mavenanalytics.io/data-playground/hospital-patient-records) by Maven Analytics. Synthetic data, January 2011 to February 2022.

```mermaid
erDiagram
    patients ||--o{ encounters : has
    payers ||--o{ encounters : covers
    organizations ||--o{ encounters : hosts
    encounters ||--o{ procedures : includes
```

## Goals and questions
- **Patient activity:** How do visits change over time? Which visit types are most common, and how long do they last? Who returns within 30 days of an inpatient stay?
- **Cost:** Which visit types, procedures and age groups cost the most?
- **Insurance:** How much does each payer cover, and what is left uncovered?

## Key insights
- Patients with no insurance account for about 70% of the uncovered amount.
- Ambulatory visits are 45% of encounters and have the highest total claim cost.
- Electrical cardioversion is about 34% of total procedure base cost.

## Recommendations
1. Guide uninsured patients to insurance enrolment or payment plans.
2. Review how often electrical cardioversion is repeated and what drives its cost.
3. Track ambulatory workload and cost to plan capacity.

## Dashboard
Four pages (Overview, Cost, Insurance, Patients) with KPI cards, slicers, a Top 10 filter and drill-through.

### Overview
![Overview page](images/overview.png)

### Cost
![Cost page](images/cost.png)

### Insurance
![Insurance page](images/insurance.png)

### Patients
![Patients page](images/patients.png)

## Files
| File | Content |
|---|---|
| `hospital_cleaning.ipynb` | Data checks and cleaning |
| `hospital_queries.sql` | SQL queries |
| `Hospital Dashboard.pbix` | Power BI report |
| `Hospital_Patient_Records_Analysis.pptx` | Presentation |

## How to run
1. Download the dataset and unzip it into a folder named `Hospital+Patient+Records` next to the notebook.
2. Run the notebook; cleaned files are saved in `clean/`.
3. Load the cleaned files into MySQL 8+ and run the SQL file.
4. Open the `.pbix` file in Power BI Desktop.

**Author:** Rana Algendi
