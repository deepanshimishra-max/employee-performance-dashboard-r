# Employee Performance Dashboard (R)

R project that builds an Excel **Employee Performance Dashboard** with
KPI metrics and conditional formatting to track KPIs across teams.

## Project Structure
```
r_project/
├── main.R                     # entry point - run this
├── R/
│   ├── 01_generate_data.R     # sample data generator (swap for real data)
│   ├── 02_calculate_kpis.R    # overall + team-wise KPI calculations
│   └── 03_build_dashboard.R   # builds the Excel workbook (openxlsx)
├── data/
│   └── employee_data.csv      # generated employee-level dataset
└── output/
    └── Employee_Performance_Dashboard.xlsx   # final deliverable
```

## Requirements
```r
install.packages(c("openxlsx", "dplyr", "ggplot2"))
```

## Run
```bash
Rscript main.R
```
This regenerates the sample dataset, recalculates all KPIs, and writes
`output/Employee_Performance_Dashboard.xlsx`.

## Using your own data
Replace the call in `main.R`:
```r
employee_data <- generate_employee_data(300)
```
with:
```r
employee_data <- read.csv("data/your_file.csv")
```
Required columns: `EmployeeID, Name, Team, Experience_Years,
PerformanceScore, Rating, Attendance_Pct, Salary`

## Dashboard Contents

**Sheet 1 — Dashboard**
- KPI cards: Total Employees, Avg Performance Score, Highest Rating,
  Avg Attendance, Teams
- Team-wise KPI table with conditional formatting:
  - **Colour scale** (red → yellow → green) on `Avg_Performance`
  - **Data bars** on `Avg_Attendance`
  - **Traffic-light highlight** on `Avg_Rating` (green ≥4, amber 3–4, red <3)
  - **Red alert fill** on any team with `Avg_Performance` < 65
  - **Green highlight** on the row with the highest `Avg_Performance`
- Legend explaining every formatting rule

**Sheet 2 — Team Charts**
- Avg Performance / Attendance / Rating / Salary by team (ggplot2 bar charts)

**Sheet 3 — Data**
- Full employee-level raw dataset (Excel table)

## Notes
- Colour thresholds (65 / 80 for status, 3 / 4 for rating) are set in
  `R/02_calculate_kpis.R` (`kpi_status()`) and `R/03_build_dashboard.R`
  — adjust them to match your organization's targets.
- Re-running `main.R` regenerates the sample data with a fixed seed
  (`set.seed(7)`), so results are reproducible.
