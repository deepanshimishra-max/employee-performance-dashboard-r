## ------------------------------------------------------------------
## main.R
## Entry point: run this file to regenerate the Employee Performance
## Dashboard end-to-end.
##
##   Rscript main.R
##
## Pipeline:
##   1. 01_generate_data.R    -> data/employee_data.csv   (sample data;
##                                swap for read.csv("data/your_file.csv")
##                                to use a real dataset with the same
##                                column names)
##   2. 02_calculate_kpis.R   -> overall + team-wise KPI calculations
##   3. 03_build_dashboard.R  -> output/Employee_Performance_Dashboard.xlsx
## ------------------------------------------------------------------

## working directory = project root
here <- function(...) file.path(getwd(), ...)

source(here("R", "01_generate_data.R"))
source(here("R", "02_calculate_kpis.R"))
source(here("R", "03_build_dashboard.R"))

## ---- 1. Data ---------------------------------------------------
## To use your own dataset instead of the generated sample, comment
## out the line below and use:
##   employee_data <- read.csv("data/your_file.csv")
## Required columns: EmployeeID, Name, Team, Experience_Years,
##                    PerformanceScore, Rating, Attendance_Pct, Salary
employee_data <- generate_employee_data(300)
write.csv(employee_data, here("data", "employee_data.csv"), row.names = FALSE)

## ---- 2. KPIs -----------------------------------------------------
overall_kpis <- calculate_overall_kpis(employee_data)
team_kpis    <- calculate_team_kpis(employee_data)
team_kpis$Status <- as.character(kpi_status(team_kpis$Avg_Performance))

print(overall_kpis)
print(team_kpis)

## ---- 3. Build dashboard workbook ----------------------------------
build_dashboard(employee_data, overall_kpis, team_kpis,
                 out_path = here("output", "Employee_Performance_Dashboard.xlsx"))
