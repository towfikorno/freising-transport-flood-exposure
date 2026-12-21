# ============================================================
# Project: P01 - Transport Infrastructure Flood Exposure
# Study area: Landkreis Freising, Bavaria, Germany
# Author: Md. Towfikul Islam
# Date: 2026-12-20
# Script: 05_Sensitivity_Analysis.R
# Purpose: Assess sensitivity to bridge and tunnel exclusion
# ============================================================

# 1. Run setup and data import

source("05_R/01_Setup_and_Data_Import.R")

# 2. Examine bridge and tunnel attributes

# Total road network

table(roads_muni$bridge, useNA = "always")

table(roads_muni$tunnel, useNA = "always")

# Total railway network

table(railways_muni$bridge, useNA = "always")

table(railways_muni$tunnel, useNA = "always")


# 3. Examine exposed bridge and tunnel attributes

# Exposed road network

table(roads_exp_muni$bridge, useNA = "always")

table(roads_exp_muni$tunnel, useNA = "always")

# Exposed railway network

table(railways_exp_muni$bridge, useNA = "always")

table(railways_exp_muni$tunnel, useNA = "always")

# Cross-tabulation of bridge and tunnel attributes

table(roads_muni$bridge, roads_muni$tunnel)

table(railways_muni$bridge, railways_muni$tunnel)

table(roads_exp_muni$bridge, roads_exp_muni$tunnel)

table(railways_exp_muni$bridge, railways_exp_muni$tunnel)


# 4. Create datasets excluding bridges and tunnels

roads_filtered <- roads_muni |>
  filter(bridge == "F", tunnel == "F")

roads_exp_filtered <- roads_exp_muni |>
  filter(bridge == "F", tunnel == "F")

railways_filtered <- railways_muni |>
  filter(bridge == "F", tunnel == "F")

railways_exp_filtered <- railways_exp_muni |>
  filter(bridge == "F", tunnel == "F")

# Check remaining features

nrow(roads_filtered)

nrow(roads_exp_filtered)

nrow(railways_filtered)

nrow(railways_exp_filtered)



# 5. Calculate filtered infrastructure lengths in kilometres

road_filtered_total_km <- sum(
  as.numeric(st_length(roads_filtered))
) / 1000

road_filtered_exposed_km <- sum(
  as.numeric(st_length(roads_exp_filtered))
) / 1000

rail_filtered_total_km <- sum(
  as.numeric(st_length(railways_filtered))
) / 1000

rail_filtered_exposed_km <- sum(
  as.numeric(st_length(railways_exp_filtered))
) / 1000

# Display calculated lengths

road_filtered_total_km

road_filtered_exposed_km

rail_filtered_total_km

rail_filtered_exposed_km



# 6. Compare baseline and filtered scenarios

sensitivity_results <- data.frame(
  network = c("Roads", "Railways"),
  
  baseline_total_km = c(
    sum(as.numeric(st_length(roads_muni))) / 1000,
    sum(as.numeric(st_length(railways_muni))) / 1000
  ),
  
  baseline_exposed_km = c(
    sum(as.numeric(st_length(roads_exp_muni))) / 1000,
    sum(as.numeric(st_length(railways_exp_muni))) / 1000
  ),
  
  filtered_total_km = c(
    road_filtered_total_km,
    rail_filtered_total_km
  ),
  
  filtered_exposed_km = c(
    road_filtered_exposed_km,
    rail_filtered_exposed_km
  )
)

sensitivity_results <- sensitivity_results |>
  mutate(
    baseline_exposure_pct =
      (baseline_exposed_km / baseline_total_km) * 100,
    
    filtered_exposure_pct =
      (filtered_exposed_km / filtered_total_km) * 100,
    
    excluded_total_km =
      baseline_total_km - filtered_total_km,
    
    excluded_exposed_km =
      baseline_exposed_km - filtered_exposed_km,
    
    exposure_change_pp =
      filtered_exposure_pct - baseline_exposure_pct
  )

print(sensitivity_results)



# 7. Calculate proportional length changes

sensitivity_results <- sensitivity_results |>
  mutate(
    total_length_removed_pct =
      (excluded_total_km / baseline_total_km) * 100,
    
    exposed_length_removed_pct =
      (excluded_exposed_km / baseline_exposed_km) * 100
  )

sensitivity_results |>
  select(
    network,
    total_length_removed_pct,
    exposed_length_removed_pct,
    exposure_change_pp
  )


# 8. Quality control of sensitivity analysis

sensitivity_qc <- c(
  
  total_length_check = all(
    sensitivity_results$filtered_total_km <=
      sensitivity_results$baseline_total_km
  ),
  
  exposed_length_check = all(
    sensitivity_results$filtered_exposed_km <=
      sensitivity_results$baseline_exposed_km
  ),
  
  exposure_consistency = all(
    sensitivity_results$filtered_exposed_km <=
      sensitivity_results$filtered_total_km
  ),
  
  positive_total_length = all(
    sensitivity_results$filtered_total_km > 0
  ),
  
  percentage_check = all(
    sensitivity_results$filtered_exposure_pct >= 0 &
      sensitivity_results$filtered_exposure_pct <= 100
  ),
  
  removed_length_check = all(
    sensitivity_results$excluded_exposed_km <=
      sensitivity_results$excluded_total_km
  )
)

print(sensitivity_qc)

stopifnot(all(sensitivity_qc))




# 9. Export sensitivity analysis results

table_dir <- "07_Outputs/02_Tables"

dir.create(
  table_dir,
  recursive = TRUE,
  showWarnings = FALSE
)

write.csv(
  sensitivity_results,
  file = file.path(
    table_dir,
    "Freising_Bridge_Tunnel_Sensitivity_Results.csv"
  ),
  row.names = FALSE,
  fileEncoding = "UTF-8"
)

# Validate exported results

exported_sensitivity <- read.csv(
  file.path(
    table_dir,
    "Freising_Bridge_Tunnel_Sensitivity_Results.csv"
  ),
  fileEncoding = "UTF-8"
)

dim(exported_sensitivity)

all.equal(sensitivity_results, exported_sensitivity)


# 10. Prepare sensitivity visualization data

sensitivity_plot_data <- data.frame(
  network = rep(sensitivity_results$network, times = 2),
  
  scenario = rep(
    c("Baseline", "Excluding bridges and tunnels"),
    each = 2
  ),
  
  exposure_pct = c(
    sensitivity_results$baseline_exposure_pct,
    sensitivity_results$filtered_exposure_pct
  )
)

print(sensitivity_plot_data)



# 11. Visualise sensitivity analysis results

plot_sensitivity <- ggplot(
  sensitivity_plot_data,
  aes(
    x = network,
    y = exposure_pct,
    fill = scenario
  )
) +
  
  geom_col(
    position = position_dodge(width = 0.8),
    width = 0.7
  ) +
  
  geom_text(
    aes(label = sprintf("%.2f%%", exposure_pct)),
    position = position_dodge(width = 0.8),
    vjust = -0.5,
    size = 3.5
  ) +
  
  scale_fill_manual(
    values = c(
      "Baseline" = "#2563EB",
      "Excluding bridges and tunnels" = "#94A3B8"
    )
  ) +
  
  scale_y_continuous(
    limits = c(0, 35),
    breaks = seq(0, 35, 5)
  ) +
  
  labs(
    title = "Sensitivity Analysis: Bridge and Tunnel Exclusion",
    subtitle = "Landkreis Freising - RP100 Scenario",
    x = "Transport network",
    y = "Exposed network length (%)",
    fill = "Scenario"
  ) +
  
  theme_minimal() +
  theme(legend.position = "bottom")

print(plot_sensitivity)


# 12. Export sensitivity analysis chart

figure_dir <- "07_Outputs/01_Figures"

dir.create(
  figure_dir,
  recursive = TRUE,
  showWarnings = FALSE
)

ggsave(
  filename = file.path(
    figure_dir,
    "Fig12_Bridge_Tunnel_Sensitivity_Analysis.png"
  ),
  plot = plot_sensitivity,
  width = 9,
  height = 5,
  units = "in",
  dpi = 300,
  bg = "white"
)

file.exists(
  file.path(
    figure_dir,
    "Fig12_Bridge_Tunnel_Sensitivity_Analysis.png"
  )
)



