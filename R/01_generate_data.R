## ------------------------------------------------------------------
## 01_generate_data.R
## Generates a synthetic Employee Performance dataset (used only when
## no real dataset is supplied). Replace this step with read.csv() on
## your own file to use real data -- the rest of the pipeline does not
## need to change as long as the column names match.
## ------------------------------------------------------------------

set.seed(7)

generate_employee_data <- function(n = 300) {

  teams <- c("Sales", "Engineering", "HR", "Finance", "Marketing", "Operations")

  first_names <- c("Aarav","Vivaan","Aditya","Ishaan","Kabir","Rohan","Ananya","Diya",
                    "Priya","Neha","Sanya","Meera","Karan","Rahul","Sneha","Pooja",
                    "Arjun","Vikram","Nisha","Tara")
  last_names  <- c("Sharma","Verma","Gupta","Reddy","Iyer","Nair","Singh","Mehta",
                    "Rao","Kapoor")

  team        <- sample(teams, n, replace = TRUE, prob = c(.22,.25,.13,.15,.13,.12))
  experience  <- round(runif(n, 0.5, 20), 1)
  base_perf   <- 60 + experience * 1.1 + rnorm(n, 0, 8)
  perf_score  <- pmin(pmax(round(base_perf, 1), 30), 100)
  rating      <- pmin(pmax(round(perf_score / 20, 1), 1), 5)
  attendance  <- pmin(pmax(round(rnorm(n, 92, 5), 1), 60), 100)
  salary      <- round(30000 + experience * 2500 + perf_score * 200 + rnorm(n, 0, 4000), -2)
  names_full  <- paste(sample(first_names, n, replace = TRUE),
                        sample(last_names,  n, replace = TRUE))

  data.frame(
    EmployeeID        = sprintf("EMP%04d", 1000 + seq_len(n)),
    Name              = names_full,
    Team              = team,
    Experience_Years  = experience,
    PerformanceScore  = perf_score,
    Rating            = rating,
    Attendance_Pct    = attendance,
    Salary            = salary,
    stringsAsFactors  = FALSE
  )
}

if (sys.nframe() == 0 || identical(environment(), globalenv())) {
  employee_data <- generate_employee_data(300)
  dir.create("data", showWarnings = FALSE)
  write.csv(employee_data, "data/employee_data.csv", row.names = FALSE)
  message("Saved data/employee_data.csv (", nrow(employee_data), " rows)")
}
