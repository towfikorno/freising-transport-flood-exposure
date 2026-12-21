# ============================================================
# Project: P01 - Transport Infrastructure Flood Exposure
# Author: Md. Towfikul Islam
# Date: 2026-12-20
# Script: 02_Municipality_Exposure_Analysis.R
# Purpose: Calculate municipality-level exposure indicators
# ============================================================

# 1. Run setup and import script

source("05_R/01_Setup_and_Data_Import.R")

# 2. Create municipality master table

municipality_table <- data.frame(
  muni_ags = as.character(municipalities$ags),
  muni_name = municipalities$name,
  area_km2 = as.numeric(st_area(municipalities)) / 1000000
)

# Check municipality master table

nrow(municipality_table)

head(municipality_table)

sum(municipality_table$area_km2)

anyDuplicated(municipality_table$muni_ags)


# 3. Calculate total road length by municipality

road_totals <- roads_muni |>
  mutate(length_km = as.numeric(st_length(geom)) / 1000) |>
  st_drop_geometry() |>
  group_by(muni_ags) |>
  summarise(road_total_km = sum(length_km), .groups = "drop")

# Check road length aggregation

nrow(road_totals)

head(road_totals)

sum(road_totals$road_total_km)

filter(road_totals, muni_ags == "09178113")

filter(road_totals, muni_ags == "09178113") |>
  pull(road_total_km)


# 4. Calculate exposed road length by municipality

road_exp_totals <- roads_exp_muni |>
  mutate(length_km = as.numeric(st_length(geom)) / 1000) |>
  st_drop_geometry() |>
  group_by(muni_ags) |>
  summarise(road_exposed_km = sum(length_km), .groups = "drop")

# Check exposed road aggregation

nrow(road_exp_totals)

head(road_exp_totals)

sum(road_exp_totals$road_exposed_km)

filter(road_exp_totals, muni_ags == "09178113") |>
  pull(road_exposed_km)


# 5. Calculate total railway length by municipality

railway_totals <- railways_muni |>
  mutate(length_km = as.numeric(st_length(geom)) / 1000) |>
  st_drop_geometry() |>
  group_by(muni_ags) |>
  summarise(rail_total_km = sum(length_km), .groups = "drop")

# Check railway length aggregation

nrow(railway_totals)

head(railway_totals)

sum(railway_totals$rail_total_km)


# 6. Calculate exposed railway length by municipality

railway_exp_totals <- railways_exp_muni |>
  mutate(length_km = as.numeric(st_length(geom)) / 1000) |>
  st_drop_geometry() |>
  group_by(muni_ags) |>
  summarise(rail_exposed_km = sum(length_km), .groups = "drop")

# Check exposed railway aggregation

nrow(railway_exp_totals)

head(railway_exp_totals)

sum(railway_exp_totals$rail_exposed_km)


# 7. Combine all municipality results

municipality_results <- municipality_table |>
  left_join(road_totals, by = "muni_ags") |>
  left_join(road_exp_totals, by = "muni_ags") |>
  left_join(railway_totals, by = "muni_ags") |>
  left_join(railway_exp_totals, by = "muni_ags")

# Check combined municipality results

nrow(municipality_results)

names(municipality_results)

head(municipality_results)

anyDuplicated(municipality_results$muni_ags)

colSums(is.na(municipality_results))


# 8. Replace missing infrastructure lengths with zero

municipality_results <- municipality_results |>
  mutate(
    road_exposed_km = coalesce(road_exposed_km, 0),
    rail_total_km = coalesce(rail_total_km, 0),
    rail_exposed_km = coalesce(rail_exposed_km, 0)
  )

# Verify missing values and district totals

colSums(is.na(municipality_results))

head(municipality_results)

colSums(municipality_results[, 3:7])

# 9. Calculate relative exposure percentages

municipality_results <- municipality_results |>
  mutate(
    road_exposure_pct = (road_exposed_km / road_total_km) * 100,
    
    rail_exposure_pct = if_else(
      rail_total_km > 0,
      (rail_exposed_km / rail_total_km) * 100,
      NA_real_
    )
  )

# Check relative exposure results

head(municipality_results)

summary(municipality_results$road_exposure_pct)

summary(municipality_results$rail_exposure_pct)

sum(is.na(municipality_results$rail_exposure_pct))

filter(municipality_results, muni_ags == "09178113") |>
  pull(road_exposure_pct)

# 10. Calculate exposure density

municipality_results <- municipality_results |>
  mutate(
    road_exp_density = road_exposed_km / area_km2,
    rail_exp_density = rail_exposed_km / area_km2
  )
# Check exposure density results

summary(municipality_results$road_exp_density)

summary(municipality_results$rail_exp_density)

filter(municipality_results, muni_ags == "09178113") |>
  select(muni_name, area_km2, road_exposed_km, road_exp_density)

dim(municipality_results)


# 11. Final quality checks

qc_checks <- c(
  municipality_count = nrow(municipality_results) == 24,
  
  unique_codes = anyDuplicated(municipality_results$muni_ags) == 0,
  
  positive_area = all(municipality_results$area_km2 > 0),
  
  road_length_check = all(
    municipality_results$road_exposed_km <=
      municipality_results$road_total_km + 0.000001
  ),
  
  rail_length_check = all(
    municipality_results$rail_exposed_km <=
      municipality_results$rail_total_km + 0.000001
  ),
  
  road_percentage_check = all(
    municipality_results$road_exposure_pct >= 0 &
      municipality_results$road_exposure_pct <= 100
  ),
  
  rail_percentage_check = all(
    municipality_results$rail_exposure_pct >= 0 &
      municipality_results$rail_exposure_pct <= 100,
    na.rm = TRUE
  )
)

print(qc_checks)


# 12. Rank municipalities by absolute road exposure

road_rank_absolute <- municipality_results |>
  arrange(desc(road_exposed_km)) |>
  select(
    muni_name,
    road_total_km,
    road_exposed_km,
    road_exposure_pct,
    road_exp_density
  )

head(road_rank_absolute, 5)



# 13. Rank municipalities by relative road exposure

road_rank_relative <- municipality_results |>
  arrange(desc(road_exposure_pct)) |>
  select(
    muni_name,
    road_total_km,
    road_exposed_km,
    road_exposure_pct,
    road_exp_density
  )

head(road_rank_relative, 5)

# 14. Rank municipalities by road exposure density

road_rank_density <- municipality_results |>
  arrange(desc(road_exp_density)) |>
  select(
    muni_name,
    area_km2,
    road_exposed_km,
    road_exposure_pct,
    road_exp_density
  )

head(road_rank_density, 5)


# 15. Rank municipalities by absolute railway exposure

rail_rank_absolute <- municipality_results |>
  filter(rail_total_km > 0) |>
  arrange(desc(rail_exposed_km)) |>
  select(
    muni_name,
    rail_total_km,
    rail_exposed_km,
    rail_exposure_pct,
    rail_exp_density
  )

head(rail_rank_absolute, 5)


# 16. Rank municipalities by relative railway exposure

rail_rank_relative <- municipality_results |>
  filter(rail_total_km > 0) |>
  arrange(desc(rail_exposure_pct)) |>
  select(
    muni_name,
    rail_total_km,
    rail_exposed_km,
    rail_exposure_pct,
    rail_exp_density
  )

head(rail_rank_relative, 5)

# 17. Rank municipalities by railway exposure density

rail_rank_density <- municipality_results |>
  filter(rail_total_km > 0) |>
  arrange(desc(rail_exp_density)) |>
  select(
    muni_name,
    area_km2,
    rail_exposed_km,
    rail_exposure_pct,
    rail_exp_density
  )

head(rail_rank_density, 5)
