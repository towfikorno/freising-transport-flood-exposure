# ============================================================
# Project: P01 - Transport Infrastructure Flood Exposure
# Study area: Landkreis Freising, Bavaria, Germany
# Author: Md. Towfikul Islam
# Date: 2026-12-20
# Script: 04_Export_Results.R
# Purpose: Export statistical and spatial analysis results
# ============================================================

# 1. Run municipality exposure analysis

source("05_R/02_Municipality_Exposure_Analysis.R")

# 2. Create output directories

table_dir <- "07_Outputs/02_Tables"

spatial_dir <- "07_Outputs/03_Spatial"

dir.create(table_dir, recursive = TRUE, showWarnings = FALSE)

dir.create(spatial_dir, recursive = TRUE, showWarnings = FALSE)

# Check output directories

dir.exists(table_dir)

dir.exists(spatial_dir)


# 3. Export municipality master results table

write.csv(
  municipality_results,
  file = file.path(
    table_dir,
    "Freising_Municipality_Exposure_Results.csv"
  ),
  row.names = FALSE,
  na = "NA",
  fileEncoding = "UTF-8"
)

# Check exported file

file.exists(
  file.path(
    table_dir,
    "Freising_Municipality_Exposure_Results.csv"
  )
)


# 4. Validate exported municipality results

exported_results <- read.csv(
  file.path(
    table_dir,
    "Freising_Municipality_Exposure_Results.csv"
  ),
  colClasses = c(muni_ags = "character"),
  na.strings = "NA",
  fileEncoding = "UTF-8"
)

# Check dataset dimensions

dim(exported_results)

# Check municipality codes

head(exported_results$muni_ags)

# Check missing railway exposure percentages

sum(is.na(exported_results$rail_exposure_pct))

# Compare exported data with original results

all.equal(municipality_results, exported_results)

# 5. Create comprehensive district summary

district_results <- data.frame(
  network = c("Roads", "Railways"),
  
  total_km = c(
    sum(municipality_results$road_total_km),
    sum(municipality_results$rail_total_km)
  ),
  
  exposed_km = c(
    sum(municipality_results$road_exposed_km),
    sum(municipality_results$rail_exposed_km)
  ),
  
  municipalities_with_network = c(
    sum(municipality_results$road_total_km > 0),
    sum(municipality_results$rail_total_km > 0)
  ),
  
  municipalities_with_exposure = c(
    sum(municipality_results$road_exposed_km > 0),
    sum(municipality_results$rail_exposed_km > 0)
  )
)

district_results <- district_results |>
  mutate(
    district_area_km2 = sum(municipality_results$area_km2),
    exposure_pct = (exposed_km / total_km) * 100,
    exposure_density = exposed_km / district_area_km2
  )

print(district_results)


# 6. Export district summary table

write.csv(
  district_results,
  file = file.path(
    table_dir,
    "Freising_District_Exposure_Summary.csv"
  ),
  row.names = FALSE,
  na = "NA",
  fileEncoding = "UTF-8"
)

# Validate exported district summary

exported_district <- read.csv(
  file.path(
    table_dir,
    "Freising_District_Exposure_Summary.csv"
  ),
  fileEncoding = "UTF-8"
)

dim(exported_district)

all.equal(district_results, exported_district)


# 7. Calculate district flood extent summary

district_area_km2 <- as.numeric(st_area(district)) / 1000000

flood_area_sum_km2 <- sum(
  as.numeric(st_area(flood_extent))
) / 1000000

flood_union <- st_union(flood_extent)

flood_area_km2 <- as.numeric(
  st_area(flood_union)
) / 1000000

flood_area_pct <- (flood_area_km2 / district_area_km2) * 100

# Check calculated values

district_area_km2

flood_area_sum_km2

flood_area_km2

flood_area_pct

# Compare summed area and dissolved area

all.equal(flood_area_sum_km2, flood_area_km2)


# 8. Create and export flood extent summary

flood_summary <- data.frame(
  scenario = "RP100",
  district_area_km2 = district_area_km2,
  flood_area_km2 = flood_area_km2,
  flood_area_pct = flood_area_pct,
  outside_flood_area_km2 = district_area_km2 - flood_area_km2,
  permanent_water_excluded = TRUE
)

print(flood_summary)

write.csv(
  flood_summary,
  file = file.path(
    table_dir,
    "Freising_RP100_Flood_Extent_Summary.csv"
  ),
  row.names = FALSE,
  fileEncoding = "UTF-8"
)

file.exists(
  file.path(
    table_dir,
    "Freising_RP100_Flood_Extent_Summary.csv"
  )
)



# 9. Prepare municipality spatial results

municipality_spatial_results <- municipalities |>
  mutate(muni_ags = as.character(ags)) |>
  select(muni_ags) |>
  left_join(
    municipality_results,
    by = "muni_ags"
  )

# Check spatial results

nrow(municipality_spatial_results)

names(municipality_spatial_results)

st_crs(municipality_spatial_results)$epsg

all(st_is_valid(municipality_spatial_results))

sum(is.na(municipality_spatial_results$rail_exposure_pct))


# 10. Export municipality spatial results

st_write(
  municipality_spatial_results,
  dsn = file.path(
    spatial_dir,
    "Freising_Municipality_Exposure_Results.gpkg"
  ),
  layer = "Freising_Municipality_Exposure_Results",
  driver = "GPKG",
  delete_layer = TRUE
)

# Check exported GeoPackage

file.exists(
  file.path(
    spatial_dir,
    "Freising_Municipality_Exposure_Results.gpkg"
  )
)


# 11. Validate exported spatial results

exported_spatial <- st_read(
  file.path(
    spatial_dir,
    "Freising_Municipality_Exposure_Results.gpkg"
  )
)

# Check number of features

nrow(exported_spatial)

# Check coordinate reference system

st_crs(exported_spatial)$epsg

# Check geometry validity

all(st_is_valid(exported_spatial))

# Compare original and exported attributes

all.equal(
  st_drop_geometry(municipality_spatial_results),
  st_drop_geometry(exported_spatial)
)

# Compare original and exported geometries

all.equal(
  st_geometry(municipality_spatial_results),
  st_geometry(exported_spatial)
)



