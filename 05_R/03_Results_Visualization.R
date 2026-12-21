# ============================================================
# Project: P01 - Transport Infrastructure Flood Exposure
# Author: Md. Towfikul Islam
# Date: 2026-12-20
# Script: 03_Results_Visualization.R
# Purpose: Visualize flood exposure results
# ============================================================

# 1. Load municipality analysis results

source("05_R/02_Municipality_Exposure_Analysis.R")
# 2. Prepare district-level comparison data

district_summary <- data.frame(
  network = c("Roads", "Railways"),
  total_km = c(
    sum(municipality_results$road_total_km),
    sum(municipality_results$rail_total_km)
  ),
  exposed_km = c(
    sum(municipality_results$road_exposed_km),
    sum(municipality_results$rail_exposed_km)
  )
)

district_summary <- district_summary |>
  mutate(exposure_pct = (exposed_km / total_km) * 100)

print(district_summary)


# 3. Create district exposure comparison chart

plot_district <- ggplot(
  district_summary,
  aes(x = network, y = exposure_pct)
) +
  geom_col(fill = "#2563EB", width = 0.5) +
  geom_text(
    aes(label = sprintf("%.2f%%", exposure_pct)),
    vjust = -0.5
  ) +
  scale_y_continuous(limits = c(0, 100)) +
  labs(
    title = "Transport Infrastructure Flood Exposure",
    subtitle = "Landkreis Freising - RP100 Scenario",
    x = "Transport network",
    y = "Exposed network length (%)"
  ) +
  theme_minimal()

print(plot_district)

# 4. Create figure output directory

figure_dir <- "07_Outputs/01_Figures"

dir.create(
  figure_dir,
  recursive = TRUE,
  showWarnings = FALSE
)

# 5. Export district exposure chart

ggsave(
  filename = file.path(
    figure_dir,
    "Fig01_District_Exposure_Comparison.png"
  ),
  plot = plot_district,
  width = 8,
  height = 5,
  units = "in",
  dpi = 300,
  bg = "white"
)

file.exists(
  file.path(
    figure_dir,
    "Fig01_District_Exposure_Comparison.png"
  )
)


# 6. Create municipality road exposure chart

plot_road_absolute <- ggplot(
  road_rank_absolute,
  aes(
    x = reorder(muni_name, road_exposed_km),
    y = road_exposed_km
  )
) +
  geom_col(fill = "#2563EB", width = 0.7) +
  coord_flip() +
  labs(
    title = "Road Flood Exposure by Municipality",
    subtitle = "Landkreis Freising - RP100 Scenario",
    x = NULL,
    y = "Exposed road length (km)"
  ) +
  theme_minimal()

print(plot_road_absolute)



# 7. Export municipality road exposure chart

ggsave(
  filename = file.path(
    figure_dir,
    "Fig02_Municipality_Road_Absolute_Exposure.png"
  ),
  plot = plot_road_absolute,
  width = 9,
  height = 8,
  units = "in",
  dpi = 300,
  bg = "white"
)


file.exists(
  file.path(
    figure_dir,
    "Fig02_Municipality_Road_Absolute_Exposure.png"
  )
)


# 8. Create relative road exposure chart

plot_road_relative <- ggplot(
  road_rank_relative,
  aes(
    x = reorder(muni_name, road_exposure_pct),
    y = road_exposure_pct
  )
) +
  geom_col(fill = "#2563EB", width = 0.7) +
  coord_flip() +
  scale_y_continuous(limits = c(0, 100)) +
  labs(
    title = "Relative Road Flood Exposure by Municipality",
    subtitle = "Landkreis Freising - RP100 Scenario",
    x = NULL,
    y = "Exposed road network (%)"
  ) +
  theme_minimal()

print(plot_road_relative)


# 9. Export relative road exposure chart

ggsave(
  filename = file.path(
    figure_dir,
    "Fig03_Municipality_Road_Relative_Exposure.png"
  ),
  plot = plot_road_relative,
  width = 9,
  height = 8,
  units = "in",
  dpi = 300,
  bg = "white"
)

file.exists(
  file.path(
    figure_dir,
    "Fig03_Municipality_Road_Relative_Exposure.png"
  )
)

# 10. Create absolute railway exposure chart

plot_rail_absolute <- ggplot(
  rail_rank_absolute,
  aes(
    x = reorder(muni_name, rail_exposed_km),
    y = rail_exposed_km
  )
) +
  geom_col(fill = "#EA580C", width = 0.7) +
  coord_flip() +
  labs(
    title = "Railway Flood Exposure by Municipality",
    subtitle = "Landkreis Freising - RP100 Scenario",
    x = NULL,
    y = "Exposed railway length (km)"
  ) +
  theme_minimal()

print(plot_rail_absolute)

# 11. Export absolute railway exposure chart

ggsave(
  filename = file.path(
    figure_dir,
    "Fig04_Municipality_Railway_Absolute_Exposure.png"
  ),
  plot = plot_rail_absolute,
  width = 9,
  height = 5,
  units = "in",
  dpi = 300,
  bg = "white"
)

file.exists(
  file.path(
    figure_dir,
    "Fig04_Municipality_Railway_Absolute_Exposure.png"
  )
)


# 12. Create relative railway exposure chart

plot_rail_relative <- ggplot(
  rail_rank_relative,
  aes(
    x = reorder(muni_name, rail_exposure_pct),
    y = rail_exposure_pct
  )
) +
  geom_col(fill = "#EA580C", width = 0.7) +
  coord_flip() +
  scale_y_continuous(limits = c(0, 100)) +
  labs(
    title = "Relative Railway Flood Exposure by Municipality",
    subtitle = "Landkreis Freising - RP100 Scenario",
    x = NULL,
    y = "Exposed railway network (%)"
  ) +
  theme_minimal()

print(plot_rail_relative)


# 13. Export relative railway exposure chart

ggsave(
  filename = file.path(
    figure_dir,
    "Fig05_Municipality_Railway_Relative_Exposure.png"
  ),
  plot = plot_rail_relative,
  width = 9,
  height = 5,
  units = "in",
  dpi = 300,
  bg = "white"
)

file.exists(
  file.path(
    figure_dir,
    "Fig05_Municipality_Railway_Relative_Exposure.png"
  )
)

# 14. Create RP100 flood extent map
map_flood_base <- ggplot() +
  geom_sf(
    data = municipalities,
    fill = "#F3F4F6",
    color = "#9CA3AF",
    linewidth = 0.3
  ) +
  
  geom_sf(
    data = flood_extent,
    aes(fill = "RP100 flood extent"),
    color = NA
  ) +
  
  geom_sf(
    data = district,
    fill = NA,
    color = "#374151",
    linewidth = 0.7
  ) +
  
  scale_fill_manual(
    values = c("RP100 flood extent" = "#2563EB"),
    name = NULL
  ) +
  
  labs(
    title = "Modelled River Flood Extent",
    subtitle = "Landkreis Freising - RP100 Scenario",
    caption = "Sources: JRC flood hazard data; Bavarian ALKIS boundaries.\nMapped permanent water bodies excluded."
  ) +
  
  theme_void() +
  theme(legend.position = "bottom")

print(map_flood_base)

"ggspatial" %in% rownames(installed.packages())
# install.packages("ggspatial")



# 15. Add cartographic elements to flood map

district_bbox <- st_bbox(district)

map_flood_extent <- map_flood_base  +
  
  coord_sf(
    xlim = c(
      district_bbox["xmin"] - 3000,
      district_bbox["xmax"] + 3000
    ),
    ylim = c(
      district_bbox["ymin"] - 5000,
      district_bbox["ymax"] + 2000
    ),
    expand = FALSE
  ) +
  
  annotation_scale(
    location = "bl",
    width_hint = 0.25
  ) +
  
  annotation_north_arrow(
    location = "tl",
    which_north = "true",
    height = grid::unit(0.9, "cm"),
    width = grid::unit(0.9, "cm")
  )

print(map_flood_extent)

# 16. Export RP100 flood extent map

ggsave(
  filename = file.path(
    figure_dir,
    "Fig06_RP100_Flood_Extent_Map.png"
  ),
  plot = map_flood_extent,
  width = 8,
  height = 9,
  units = "in",
  dpi = 300,
  bg = "white"
)

file.exists(
  file.path(
    figure_dir,
    "Fig06_RP100_Flood_Extent_Map.png"
  )
)

# 17. Create transport infrastructure exposure map

map_transport_exposure <- ggplot() +
  
  geom_sf(
    data = municipalities,
    fill = "#F3F4F6",
    color = "#9CA3AF",
    linewidth = 0.3
  ) +
  
  geom_sf(
    data = flood_extent,
    aes(fill = "RP100 flood extent"),
    color = NA
  ) +
  
  geom_sf(
    data = roads_muni,
    aes(color = "Mapped roads"),
    linewidth = 0.12
  ) +
  
  geom_sf(
    data = railways_muni,
    aes(color = "Mapped railways"),
    linewidth = 0.35
  ) +
  
  geom_sf(
    data = roads_exp_muni,
    aes(color = "Exposed roads"),
    linewidth = 0.35
  ) +
  
  geom_sf(
    data = railways_exp_muni,
    aes(color = "Exposed railways"),
    linewidth = 0.6
  ) +
  
  geom_sf(
    data = district,
    fill = NA,
    color = "#374151",
    linewidth = 0.7
  ) +
  
  scale_fill_manual(
    values = c("RP100 flood extent" = "#BFDBFE"),
    name = NULL
  ) +
  
  scale_color_manual(
    values = c(
      "Mapped roads" = "#B0B0B0",
      "Mapped railways" = "#525252",
      "Exposed roads" = "#1D4ED8",
      "Exposed railways" = "#EA580C"
    ),
    name = NULL
  ) +
  
  labs(
    title = "Transport Infrastructure Flood Exposure",
    subtitle = "Landkreis Freising - RP100 Scenario",
    caption = "Sources: JRC flood hazard data; OpenStreetMap contributors; Bavarian ALKIS boundaries.\nModelled spatial exposure, excluding mapped permanent water bodies."
  ) +
  
  theme_void() +
  theme(
    legend.position = "bottom",
    legend.box = "vertical"
  ) +
  
  guides(color = guide_legend(nrow = 2))

print(map_transport_exposure)


# 18. Finalize transport exposure map

map_transport_final <- map_transport_exposure +
  
  coord_sf(
    xlim = c(
      district_bbox["xmin"] - 3000,
      district_bbox["xmax"] + 3000
    ),
    ylim = c(
      district_bbox["ymin"] - 5000,
      district_bbox["ymax"] + 2000
    ),
    expand = FALSE
  ) +
  
  annotation_scale(
    location = "bl",
    width_hint = 0.25
  ) +
  
  annotation_north_arrow(
    location = "tl",
    which_north = "true",
    height = grid::unit(0.9, "cm"),
    width = grid::unit(0.9, "cm")
  )

print(map_transport_final)


# 19. Export transport infrastructure exposure map

ggsave(
  filename = file.path(
    figure_dir,
    "Fig07_Transport_Infrastructure_Exposure_Map.png"
  ),
  plot = map_transport_final,
  width = 8,
  height = 9,
  units = "in",
  dpi = 300,
  bg = "white"
)


file.exists(
  file.path(
    figure_dir,
    "Fig07_Transport_Infrastructure_Exposure_Map.png"
  )
)

# 20. Join exposure statistics to municipality geometry

municipality_map <- municipalities |>
  mutate(muni_ags = as.character(ags)) |>
  select(muni_ags) |>
  left_join(
    municipality_results,
    by = "muni_ags"
  )

# Check municipality map data

nrow(municipality_map)

names(municipality_map)

st_crs(municipality_map)$epsg

sum(is.na(municipality_map$road_exposure_pct))

sum(is.na(municipality_map$rail_exposure_pct))


# 21. Create relative road exposure choropleth map

map_road_choropleth <- ggplot() +
  
  geom_sf(
    data = municipality_map,
    aes(fill = road_exposure_pct),
    color = "#6B7280",
    linewidth = 0.3
  ) +
  
  geom_sf(
    data = district,
    fill = NA,
    color = "#374151",
    linewidth = 0.7
  ) +
  
  scale_fill_gradient(
    low = "#EFF6FF",
    high = "#1D4ED8",
    limits = c(0, 100),
    breaks = c(0, 25, 50, 75, 100),
    name = "Road exposure (%)"
  ) +
  
  labs(
    title = "Relative Road Flood Exposure",
    subtitle = "Municipalities of Landkreis Freising - RP100",
    caption = "Sources: JRC flood hazard data; OpenStreetMap contributors;\nBavarian ALKIS boundaries. Own calculation."
  ) +
  
  theme_void() +
  theme(legend.position = "bottom")

print(map_road_choropleth)


# 22. Finalize road exposure choropleth

map_road_choropleth_final <- map_road_choropleth +
  
  geom_sf_text(
    data = filter(
      municipality_map,
      muni_name %in% head(road_rank_relative$muni_name, 5)
    ),
    aes(label = muni_name),
    size = 3,
    check_overlap = TRUE
  ) +
  
  coord_sf(
    xlim = c(
      district_bbox["xmin"] - 3000,
      district_bbox["xmax"] + 3000
    ),
    ylim = c(
      district_bbox["ymin"] - 5000,
      district_bbox["ymax"] + 2000
    ),
    expand = FALSE
  ) +
  
  annotation_scale(
    location = "bl",
    width_hint = 0.25
  ) +
  
  annotation_north_arrow(
    location = "tl",
    which_north = "true",
    height = grid::unit(0.9, "cm"),
    width = grid::unit(0.9, "cm")
  )

print(map_road_choropleth_final)


# 23. Export municipality road exposure map

ggsave(
  filename = file.path(
    figure_dir,
    "Fig08_Municipality_Road_Relative_Exposure_Map.png"
  ),
  plot = map_road_choropleth_final,
  width = 8,
  height = 9,
  units = "in",
  dpi = 300,
  bg = "white"
)

file.exists(
  file.path(
    figure_dir,
    "Fig08_Municipality_Road_Relative_Exposure_Map.png"
  )
)


# 24. Create municipality railway exposure map

map_rail_choropleth <- ggplot() +
  
  geom_sf(
    data = municipality_map,
    aes(fill = rail_exposure_pct),
    color = "#6B7280",
    linewidth = 0.3
  ) +
  
  geom_sf(
    data = district,
    fill = NA,
    color = "#374151",
    linewidth = 0.7
  ) +
  
  scale_fill_gradient(
    low = "#EFF6FF",
    high = "#1D4ED8",
    limits = c(0, 100),
    breaks = c(0, 25, 50, 75, 100),
    na.value = "#D1D5DB",
    name = "Railway exposure (%)"
  ) +
  
  labs(
    title = "Relative Railway Flood Exposure",
    subtitle = "Municipalities of Landkreis Freising - RP100",
    caption = "Grey: No mapped railway infrastructure (not applicable).\nSources: JRC flood hazard data; OpenStreetMap contributors;\nBavarian ALKIS boundaries. Own calculation."
  ) +
  
  theme_void() +
  theme(legend.position = "bottom")

print(map_rail_choropleth)


# 25. Finalise railway exposure map

map_rail_choropleth_final <- map_rail_choropleth +
  
  geom_sf_text(
    data = filter(
      municipality_map,
      muni_name %in% head(rail_rank_relative$muni_name, 5)
    ),
    aes(label = muni_name),
    size = 3,
    check_overlap = TRUE
  ) +
  
  coord_sf(
    xlim = c(
      district_bbox["xmin"] - 3000,
      district_bbox["xmax"] + 3000
    ),
    ylim = c(
      district_bbox["ymin"] - 5000,
      district_bbox["ymax"] + 2000
    ),
    expand = FALSE
  ) +
  
  annotation_scale(
    location = "bl",
    width_hint = 0.25
  ) +
  
  annotation_north_arrow(
    location = "tl",
    which_north = "true",
    height = grid::unit(0.9, "cm"),
    width = grid::unit(0.9, "cm")
  )

print(map_rail_choropleth_final)


# 26. Export municipality railway exposure map

ggsave(
  filename = file.path(
    figure_dir,
    "Fig09_Municipality_Railway_Relative_Exposure_Map.png"
  ),
  plot = map_rail_choropleth_final,
  width = 8,
  height = 9,
  units = "in",
  dpi = 300,
  bg = "white"
)

file.exists(
  file.path(
    figure_dir,
    "Fig09_Municipality_Railway_Relative_Exposure_Map.png"
  )
)


# 27. Visualise road exposure density

plot_road_density <- ggplot(
  road_rank_density,
  aes(
    x = reorder(muni_name, road_exp_density),
    y = road_exp_density
  )
) +
  geom_col(fill = "#2563EB", width = 0.7) +
  coord_flip() +
  labs(
    title = "Road Flood Exposure Density by Municipality",
    subtitle = "Landkreis Freising - RP100 Scenario",
    x = NULL,
    y = "Exposed road length per unit area (km/km²)"
  ) +
  theme_minimal()

print(plot_road_density)


# 28. Export road exposure density chart

ggsave(
  filename = file.path(
    figure_dir,
    "Fig10_Municipality_Road_Exposure_Density.png"
  ),
  plot = plot_road_density,
  width = 9,
  height = 8,
  units = "in",
  dpi = 300,
  bg = "white"
)

file.exists(
  file.path(
    figure_dir,
    "Fig10_Municipality_Road_Exposure_Density.png"
  )
)

# 29. Visualise railway exposure density

plot_rail_density <- ggplot(
  rail_rank_density,
  aes(
    x = reorder(muni_name, rail_exp_density),
    y = rail_exp_density
  )
) +
  geom_col(fill = "#EA580C", width = 0.7) +
  coord_flip() +
  labs(
    title = "Railway Flood Exposure Density by Municipality",
    subtitle = "Landkreis Freising - RP100 Scenario",
    x = NULL,
    y = "Exposed railway length per unit area (km/km²)",
    caption = "Only municipalities with mapped railways are shown."
  ) +
  theme_minimal()

print(plot_rail_density)


# 30. Export railway exposure density chart

ggsave(
  filename = file.path(
    figure_dir,
    "Fig11_Municipality_Railway_Exposure_Density.png"
  ),
  plot = plot_rail_density,
  width = 9,
  height = 5,
  units = "in",
  dpi = 300,
  bg = "white"
)

file.exists(
  file.path(
    figure_dir,
    "Fig11_Municipality_Railway_Exposure_Density.png"
  )
)


