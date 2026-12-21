# ============================================================
# Project: P01 - Transport Infrastructure Flood Exposure
# Study area: Landkreis Freising, Bavaria, Germany
# Author: Md. Towfikul Islam
# Date: 2026-12-20
# Script: 01_Setup_and_Data_Import.R
# Purpose: Prepare R environment and import spatial datasets
# ============================================================

# 1. Check working directory
getwd()

# 2. Check required packages

packages <- c("sf", "dplyr", "ggplot2", "ggspatial")

setNames(packages %in% rownames(installed.packages()), packages)

# Install only if not already installed
# install.packages("sf")

# 3. Load required packages

library(sf)
library(dplyr)
library(ggplot2)
library(ggspatial)

# 4. Define processed data directory

data_dir <- "03_Data/02_Processed"

# List available GeoPackage files

list.files(data_dir, pattern = "\\.gpkg$")

# 5. Import district boundary

district <- st_read(
  file.path(data_dir, "Freising_District.gpkg")
)

# 6. Explore district data

nrow(district)

names(district)

st_crs(district)$epsg

st_is_valid(district)

as.numeric(st_area(district)) / 1000000

# 7. Import municipality boundaries

municipalities <- st_read(
  file.path(data_dir, "Freising_Municipalities.gpkg")
)

# Check municipality data

nrow(municipalities)

st_crs(municipalities)$epsg

all(st_is_valid(municipalities))

sum(as.numeric(st_area(municipalities))) / 1000000

# 8. Import total roads by municipality

roads_muni <- st_read(
  file.path(data_dir, "Freising_Roads_By_Municipality.gpkg")
)

# Check road data

nrow(roads_muni)

names(roads_muni)

st_crs(roads_muni)$epsg

all(st_is_valid(roads_muni))

sum(as.numeric(st_length(roads_muni))) / 1000


# 9. Import exposed roads by municipality

roads_exp_muni <- st_read(
  file.path(
    data_dir,
    "Freising_Roads_RP100_Exposed_By_Municipality.gpkg"
  )
)

# Check exposed road data

nrow(roads_exp_muni)

st_crs(roads_exp_muni)$epsg

all(st_is_valid(roads_exp_muni))

sum(as.numeric(st_length(roads_exp_muni))) / 1000

# 10. Import total railways by municipality

railways_muni <- st_read(
  file.path(data_dir, "Freising_Railways_By_Municipality.gpkg")
)

# Check railway data

nrow(railways_muni)

names(railways_muni)

st_crs(railways_muni)$epsg

all(st_is_valid(railways_muni))

sum(as.numeric(st_length(railways_muni))) / 1000


# 11. Import exposed railways by municipality

railways_exp_muni <- st_read(
  file.path(
    data_dir,
    "Freising_Railways_RP100_Exposed_By_Municipality.gpkg"
  )
)

# Check exposed railway data

nrow(railways_exp_muni)

st_crs(railways_exp_muni)$epsg

all(st_is_valid(railways_exp_muni))

sum(as.numeric(st_length(railways_exp_muni))) / 1000


# 12. Import RP100 flood extent

flood_extent <- st_read(
  file.path(data_dir, "Freising_RP100_Flood_Extent.gpkg")
)

# Check flood extent data

nrow(flood_extent)

names(flood_extent)

st_crs(flood_extent)$epsg

all(st_is_valid(flood_extent))

unique(flood_extent$flood)

sum(as.numeric(st_area(flood_extent))) / 1000000




