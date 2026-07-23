## ------------------------------------------------------------------
## 02_calculate_kpis.R
## Computes the headline KPI metrics and the team-wise KPI summary
## table that the dashboard's conditional formatting is applied to.
## ------------------------------------------------------------------

suppressPackageStartupMessages(library(dplyr))

## Headline KPI cards (whole company) ---------------------------------
calculate_overall_kpis <- function(df) {
  list(
    total_employees   = nrow(df),
    avg_performance    = round(mean(df$PerformanceScore), 1),
    highest_rating     = max(df$Rating),
    avg_attendance     = round(mean(df$Attendance_Pct), 1),
    total_teams        = length(unique(df$Team))
  )
}

## Team-wise KPI table (this is what gets conditional formatting) -----
calculate_team_kpis <- function(df) {
  df %>%
    group_by(Team) %>%
    summarise(
      Headcount        = n(),
      Avg_Performance  = round(mean(PerformanceScore), 1),
      Avg_Attendance   = round(mean(Attendance_Pct), 1),
      Avg_Rating       = round(mean(Rating), 2),
      Avg_Salary       = round(mean(Salary), 0),
      Avg_Experience   = round(mean(Experience_Years), 1),
      Top_Performer    = Name[which.max(PerformanceScore)],
      .groups = "drop"
    ) %>%
    arrange(desc(Avg_Performance)) %>%
    as.data.frame()
}

## Simple KPI status flag used for a traffic-light style column ------
##   Green  >= 80   |  Yellow 65-79   |  Red < 65
kpi_status <- function(score) {
  cut(score,
      breaks = c(-Inf, 65, 80, Inf),
      labels = c("Needs Attention", "On Track", "Excellent"),
      right  = FALSE)
}
