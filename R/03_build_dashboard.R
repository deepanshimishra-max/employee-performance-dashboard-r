## ------------------------------------------------------------------
## 03_build_dashboard.R
## Builds Employee_Performance_Dashboard.xlsx using openxlsx:
##   - Dashboard sheet   : KPI cards + team KPI table with conditional
##                         formatting (colour scale, data bars, icon
##                         set, and a "needs attention" highlight rule)
##   - Team Chart sheet  : embedded ggplot2 bar chart, one per KPI
##   - Data sheet        : raw employee-level data
## ------------------------------------------------------------------

suppressPackageStartupMessages({
  library(openxlsx)
  library(ggplot2)
})

build_dashboard <- function(employee_data,
                            overall_kpis,
                            team_kpis,
                            out_path = "output/Employee_Performance_Dashboard.xlsx") {

  ## ---- palette (blue corporate theme, matches Excel dashboard set) ----
  NAVY       <- "#1F3864"
  DARK_BLUE  <- "#1F4E78"
  BLUE       <- "#2E75B6"
  LIGHT_BLUE <- "#D9E7F5"
  RED        <- "#C00000"
  GREEN      <- "#548235"
  AMBER      <- "#BF8F00"
  WHITE      <- "#FFFFFF"

  wb <- createWorkbook()

  ## =========================================================
  ## 1. DASHBOARD SHEET
  ## =========================================================
  addWorksheet(wb, "Dashboard", gridLines = FALSE)
  ws <- "Dashboard"
  setColWidths(wb, ws, cols = 1:9, widths = c(16,14,14,14,14,14,14,16,18))

  ## Title bar
  mergeCells(wb, ws, cols = 1:9, rows = 1)
  writeData(wb, ws, "Employee Performance Dashboard", startCol = 1, startRow = 1)
  addStyle(wb, ws, createStyle(fontSize = 20, textDecoration = "bold",
                               fontColour = WHITE, fgFill = NAVY,
                               halign = "left", valign = "center"),
           rows = 1, cols = 1:9, gridExpand = TRUE)
  setRowHeights(wb, ws, rows = 1, heights = 34)

  writeData(wb, ws, "Week 2 | KPI Metrics & Team-wise Conditional Formatting Tracker",
            startCol = 1, startRow = 2)
  addStyle(wb, ws, createStyle(fontSize = 10, textDecoration = "italic",
                               fontColour = "#44546A"),
           rows = 2, cols = 1)

  ## ---- KPI cards (row 4 = label, row 5 = value) ----
  kpi_labels <- c("TOTAL EMPLOYEES", "AVG PERFORMANCE SCORE", "HIGHEST RATING",
                  "AVG ATTENDANCE", "TEAMS")
  kpi_values <- c(overall_kpis$total_employees,
                  overall_kpis$avg_performance,
                  overall_kpis$highest_rating,
                  paste0(overall_kpis$avg_attendance, "%"),
                  overall_kpis$total_teams)

  label_style <- createStyle(fontSize = 10, textDecoration = "bold", fontColour = WHITE,
                              fgFill = BLUE, halign = "center", valign = "center",
                              border = "TopBottomLeftRight", borderColour = "#BFBFBF")
  value_style <- createStyle(fontSize = 16, textDecoration = "bold", fontColour = NAVY,
                              fgFill = LIGHT_BLUE, halign = "center", valign = "center",
                              border = "TopBottomLeftRight", borderColour = "#BFBFBF")

  for (i in seq_along(kpi_labels)) {
    writeData(wb, ws, kpi_labels[i], startCol = i, startRow = 4)
    writeData(wb, ws, kpi_values[i],  startCol = i, startRow = 5)
    addStyle(wb, ws, label_style, rows = 4, cols = i)
    addStyle(wb, ws, value_style, rows = 5, cols = i)
  }
  setRowHeights(wb, ws, rows = 4, heights = 18)
  setRowHeights(wb, ws, rows = 5, heights = 28)

  ## ---- Team KPI table with conditional formatting ----
  tbl_start_row <- 8
  writeData(wb, ws, "Team-wise KPI Tracker", startCol = 1, startRow = tbl_start_row - 1)
  addStyle(wb, ws, createStyle(fontSize = 12, textDecoration = "bold",
                               fontColour = WHITE, fgFill = DARK_BLUE,
                               halign = "left", valign = "center"),
           rows = tbl_start_row - 1, cols = 1:8, gridExpand = TRUE)
  mergeCells(wb, ws, cols = 1:8, rows = tbl_start_row - 1)

  writeDataTable(wb, ws, team_kpis, startCol = 1, startRow = tbl_start_row,
                 tableStyle = "TableStyleMedium9", withFilter = FALSE)

  data_first_row <- tbl_start_row + 1
  data_last_row  <- tbl_start_row + nrow(team_kpis)
  col_idx <- function(name) match(name, names(team_kpis))

  ## 1) Colour scale on Avg_Performance (red -> yellow -> green)
  conditionalFormatting(wb, ws,
                         cols = col_idx("Avg_Performance"),
                         rows = data_first_row:data_last_row,
                         type = "colourScale",
                         style = c(RED, "#FFEB84", GREEN))

  ## 2) Data bars on Avg_Attendance
  conditionalFormatting(wb, ws,
                         cols = col_idx("Avg_Attendance"),
                         rows = data_first_row:data_last_row,
                         type = "databar",
                         style = c(BLUE, BLUE))

  ## 3) Traffic-light style highlight on Avg_Rating (manual cellIs rules,
  ##    since this openxlsx version does not support type = "iconset")
  rating_col <- col_idx("Avg_Rating")
  conditionalFormatting(wb, ws, cols = rating_col,
                         rows = data_first_row:data_last_row,
                         rule = ">=4",
                         style = createStyle(fgFill = "#C6EFCE", fontColour = "#006100"))
  conditionalFormatting(wb, ws, cols = rating_col,
                         rows = data_first_row:data_last_row,
                         rule = "<4",
                         style = createStyle(fgFill = "#FFEB9C", fontColour = "#9C6500"))
  conditionalFormatting(wb, ws, cols = rating_col,
                         rows = data_first_row:data_last_row,
                         rule = "<3",
                         style = createStyle(fgFill = "#FFC7CE", fontColour = "#9C0006"))

  ## 4) Explicit "needs attention" highlight: Avg_Performance < 65 -> red fill
  alert_style <- createStyle(fgFill = "#FFC7CE", fontColour = "#9C0006",
                              textDecoration = "bold")
  conditionalFormatting(wb, ws,
                         cols = col_idx("Avg_Performance"),
                         rows = data_first_row:data_last_row,
                         rule = "<65",
                         style = alert_style)

  ## 5) Highlight top team (Avg_Performance == MAX) in green/gold
  best_style <- createStyle(fgFill = "#C6EFCE", fontColour = "#006100",
                             textDecoration = "bold")
  max_formula <- paste0("$", int2col(col_idx("Avg_Performance")), data_first_row,
                         "=MAX($", int2col(col_idx("Avg_Performance")), "$",
                         data_first_row, ":$", int2col(col_idx("Avg_Performance")), "$",
                         data_last_row, ")")
  conditionalFormatting(wb, ws,
                         cols = 1:ncol(team_kpis),
                         rows = data_first_row:data_last_row,
                         rule = max_formula,
                         style = best_style,
                         type = "expression")

  freezePane(wb, ws, firstActiveRow = data_first_row, firstActiveCol = 2)

  ## ---- Legend for the conditional formatting ----
  legend_row <- data_last_row + 3
  writeData(wb, ws, "Conditional Formatting Legend:", startCol = 1, startRow = legend_row)
  addStyle(wb, ws, createStyle(textDecoration = "bold", fontColour = NAVY),
           rows = legend_row, cols = 1)
  legend_items <- list(
    c("Avg_Performance", "Colour scale (red -> green) + red highlight if < 65"),
    c("Avg_Attendance",  "Data bar (relative length = attendance %)"),
    c("Avg_Rating",      "Traffic-light highlight: green >=4, amber 3-4, red <3"),
    c("Best team",       "Green highlight on the row with the highest Avg_Performance")
  )
  for (i in seq_along(legend_items)) {
    r <- legend_row + i
    writeData(wb, ws, legend_items[[i]][1], startCol = 1, startRow = r)
    writeData(wb, ws, legend_items[[i]][2], startCol = 2, startRow = r)
    addStyle(wb, ws, createStyle(textDecoration = "bold"), rows = r, cols = 1)
    mergeCells(wb, ws, cols = 2:8, rows = r)
  }

  ## =========================================================
  ## 2. TEAM CHARTS SHEET  (ggplot2 charts embedded as images)
  ## =========================================================
  addWorksheet(wb, "Team Charts", gridLines = FALSE)
  ws2 <- "Team Charts"
  writeData(wb, ws2, "Team KPI Charts", startCol = 1, startRow = 1)
  addStyle(wb, ws2, createStyle(fontSize = 16, textDecoration = "bold",
                                 fontColour = WHITE, fgFill = NAVY,
                                 halign = "left", valign = "center"),
           rows = 1, cols = 1:8, gridExpand = TRUE)
  mergeCells(wb, ws2, cols = 1:8, rows = 1)
  setRowHeights(wb, ws2, rows = 1, heights = 28)

  theme_dash <- theme_minimal(base_size = 12) +
    theme(plot.title = element_text(face = "bold", colour = "#1F3864"))

  p1 <- ggplot(team_kpis, aes(x = reorder(Team, -Avg_Performance), y = Avg_Performance)) +
    geom_col(fill = "#2E75B6") +
    labs(title = "Average Performance Score by Team", x = NULL, y = "Avg Performance") +
    theme_dash

  p2 <- ggplot(team_kpis, aes(x = reorder(Team, -Avg_Attendance), y = Avg_Attendance)) +
    geom_col(fill = "#5B9BD5") +
    labs(title = "Average Attendance % by Team", x = NULL, y = "Avg Attendance %") +
    theme_dash

  p3 <- ggplot(team_kpis, aes(x = reorder(Team, -Avg_Rating), y = Avg_Rating)) +
    geom_col(fill = "#ED7D31") +
    labs(title = "Average Rating by Team", x = NULL, y = "Avg Rating") +
    theme_dash

  p4 <- ggplot(team_kpis, aes(x = reorder(Team, -Avg_Salary), y = Avg_Salary)) +
    geom_col(fill = "#70AD47") +
    labs(title = "Average Salary by Team", x = NULL, y = "Avg Salary") +
    theme_dash

  chart_positions <- list(
    list(col = 1, row = 3,  plot = p1, file = "chart_perf.png"),
    list(col = 7, row = 3,  plot = p2, file = "chart_attendance.png"),
    list(col = 1, row = 23, plot = p3, file = "chart_rating.png"),
    list(col = 7, row = 23, plot = p4, file = "chart_salary.png")
  )
  tmp_dir <- tempdir()
  for (item in chart_positions) {
    fpath <- file.path(tmp_dir, item$file)
    ggsave(fpath, plot = item$plot, width = 6, height = 4.2, dpi = 150, bg = "white")
    insertImage(wb, ws2, file = fpath, startCol = item$col, startRow = item$row,
                width = 6, height = 4.2, units = "in", dpi = 150)
  }

  ## =========================================================
  ## 3. RAW DATA SHEET
  ## =========================================================
  addWorksheet(wb, "Data")
  writeDataTable(wb, "Data", employee_data, tableStyle = "TableStyleMedium9")
  setColWidths(wb, "Data", cols = 1:ncol(employee_data), widths = "auto")
  freezePane(wb, "Data", firstActiveRow = 2, firstActiveCol = 2)

  worksheetOrder(wb) <- c(which(names(wb) == "Dashboard"),
                           which(names(wb) == "Team Charts"),
                           which(names(wb) == "Data"))

  dir.create(dirname(out_path), showWarnings = FALSE, recursive = TRUE)
  saveWorkbook(wb, out_path, overwrite = TRUE)
  message("Saved: ", out_path)
  invisible(out_path)
}
