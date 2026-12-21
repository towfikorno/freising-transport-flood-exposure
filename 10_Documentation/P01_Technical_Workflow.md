# P01 — Technical workflow and quality assurance

**Project:** Geospatial Assessment of Transport Infrastructure Exposure to River Flooding in the District of Freising  
**Author:** Md. Towfikul Islam  
**Study area:** Landkreis Freising, Bavaria, Germany  
**Portfolio version:** 1.0 | **Documentation date:** 21 December 2026  
**Scenario:** JRC modelled 100-year river flood (RP100)

## 1. Purpose and analytical scope

This project identifies mapped road and railway segments that intersect modelled river-flood inundation areas and summarises their exposure at district and municipality level. The main outputs are absolute exposed network length (km), relative exposure (% of mapped network length) and exposure density (km/km²).

The implemented workflow uses QGIS for source inspection, spatial preparation and intersection, and R for length accounting, aggregation, cartography, exports and sensitivity analysis. The primary quantitative hazard dataset is the Joint Research Centre (JRC) RP100 raster; Bavarian Landesamt für Umwelt (LfU) HQ100 mapping is used only as a visual reference. The earlier literature and methodology document proposed official HQ100 as a possible primary dataset. This document records the actual implementation using JRC rather than treating the two products as interchangeable.

RP100 represents a nominal 100-year return period (approximately 1% annual exceedance probability under the model assumptions). The outputs represent geographical exposure, not observed flooding, physical damage, probability of infrastructure failure, network disruption, vulnerability or future climate change impacts. Only this return-period scenario was quantified.

## 2. Data provenance

| ID | Input and provider | Role and source details |
|---|---|---|
| D001 | Bavarian Surveying Administration (ALKIS), `VerwaltungsEinheit.shp` | District and municipality boundaries; source EPSG:25832. Retrieved 20 December 2026; exact release pending confirmation. Recorded licence: CC BY 4.0. |
| D002 | © OpenStreetMap contributors; Geofabrik Oberbayern extract, `oberbayern.gpkg` | Road and railway line features; archive `oberbayern-261219-free.gpkg`, retrieved 20 December 2026. Date of 19 December inferred from archive name; precise snapshot time not confirmed. Recorded licence: ODbL 1.0. |
| D003 | European Commission JRC / Copernicus Emergency Management Service river flood hazard maps, v3.1.1 | `Europe_RP100_filled_depth.tif`; WGS84, 3 arc-second grid (about 90 m nominal; approximately 62 × 93 m locally). Depth in metres; NoData = −9999. Supplementary permanent-water and spurious-depth rasters. Recorded licence: ODbL 1.0. |
| S001 | Bayerisches Landesamt für Umwelt (LfU) | Live WMS layer `hwgf_hq100` (Hochwassergefahrenflächen HQ100), used solely for qualitative spatial comparison. Recorded licence: CC BY 4.0. |

Source URL and licence references are listed in Section 12. The data inventory workbook (`P01_Data_Inventory_and_Metadata.xlsx`) records additional provenance and download references; its updated QC statuses retain unresolved metadata and source-quality items. Provider licence terms and file-specific credits are recorded in [DATA_SOURCES.md](../DATA_SOURCES.md). Exact source release timestamps remain open where noted.

## 3. Software and project organisation

- QGIS 3.44.12 (Solothurn), Windows: raster and vector processing, geometry checks, live WMS comparison.
- R 4.6.1 and RStudio: `sf`, `dplyr`, `ggplot2`, `ggspatial`.
- R spatial libraries reported: GEOS 3.14.1, GDAL 3.12.1, PROJ 9.7.1.
- Working CRS: ETRS89 / UTM zone 32N (EPSG:25832), with metre-based geometry measurements.
- R environment record: `10_Documentation/R_Session_Info.txt`.

The paths below describe the original working project, relative to its root, `P01_Bavaria_Climate_Risk`.

| Folder | Contents |
|---|---|
| `01_Research_Design/` | Research scope and design |
| `02_Literature/` | Literature database and methodological synthesis |
| `03_Data/01_Raw/` | Original source datasets and supporting metadata |
| `03_Data/02_Processed/` | Prepared spatial inputs for R |
| `03_Data/03_Meta Data/` | Data inventory and metadata |
| `04_QGIS/` | QGIS project, `P01_Flood_Exposure_Freising.qgz` |
| `05_R/` | Five analysis and export scripts |
| `07_Outputs/01_Figures/` | Twelve generated figures |
| `07_Outputs/02_Tables/` | Four CSV results tables |
| `07_Outputs/03_Spatial/` | Municipality exposure GeoPackage |
| `08_Reports/` | Final analytical report |
| `10_Documentation/` | Technical workflow, session information, plausibility-check evidence |

## 4. QGIS spatial preparation

### 4.1 Administrative boundaries

1. Open the ALKIS administrative layer and select Landkreis Freising using `"gml_id" = 'DE09178'`.
2. Select constituent municipalities using `"art" = 'Gemeinde' AND "rs" LIKE '09178%'`.
3. Retain the district polygon and all 24 municipality polygons, including municipality names and official AGS identifiers.
4. Save as `Freising_District.gpkg` and `Freising_Municipalities.gpkg` in EPSG:25832. Inspect geometry validity and area.
5. The district area and summed municipality area agree at 800.0181 km². Area agreement is a useful check, not a complete topology test for gaps and overlapping boundaries.

### 4.2 Transport networks

Use the Geofabrik OSM road and railway layers (`gis_osm_roads_free` and `gis_osm_railways_free`). Select the following road classes:

    "fclass" IN (
      'motorway', 'motorway_link', 'trunk', 'trunk_link',
      'primary', 'primary_link', 'secondary', 'secondary_link',
      'tertiary', 'tertiary_link', 'residential', 'unclassified',
      'living_street', 'service', 'busway'
    )

This selection includes major, local and service roads but excludes paths, footways, cycleways, tracks and other unselected classes. It is not a comprehensive inventory of every potentially motor-accessible route.

For the conventional railway inventory, use:

    "fclass" = 'rail'

This excludes other railway classes and does not establish operational status. Preserve source identifiers, class and bridge/tunnel attributes. Clip selected lines to the district boundary and ensure that output geometries use EPSG:25832. Save `Freising_Roads.gpkg` and `Freising_Railways.gpkg`.

### 4.3 Flood hazard preparation

The JRC RP100 depth raster is the analytical input. Permanent water is excluded so that the resulting footprint represents modelled additional inundation rather than the full water-covered area.

| Step | Processing operation and recorded settings | Output |
|---|---|---|
| 1 | Clip the depth raster to an extent encompassing the district, retaining the native WGS84 grid and NoData semantics. Local grid: 656 × 438 cells; positive local depths 0.1–10.112 m. | `Freising_RP100_Depth_Extent.tif` |
| 2 | Clip permanent-water and spurious-depth auxiliary rasters to the same aligned extent/grid. No valid spurious-depth flags were found in the clipped auxiliary mask. | `Freising_Permanent_Water_Extent.tif`, `Freising_Spurious_Depth_Extent.tif` |
| 3 | Create a preliminary positive-depth mask (depth > 0). | `Freising_RP100_Inundation_Mask.tif` |
| 4 | GDAL raster calculation using A = clipped depth and B = clipped permanent water: `(A > 0) * (B != 1)`. Use aligned grids, `--extent=fail`, `--hideNoData`, Byte output, NoData = 0. Retain value 1 as inundation outside mapped permanent water. | `Freising_RP100_Inundation_ExclPermanentWater.tif` |
| 5 | Polygonize the binary mask (4-connected, flood attribute = 1). The recorded output contains 860 polygons. Save the previously temporary intermediate. | `Freising_RP100_Vectorized.gpkg` |
| 6 | Reproject polygons to EPSG:25832, preserving attributes; save the intermediate. | `Freising_RP100_Reprojected.gpkg` |
| 7 | Clip reprojected polygons to the district boundary. Confirm validity and the retained flood class. | `Freising_RP100_Flood_Extent.gpkg` (315 multipolygon features) |

In the filter, source negative NoData values do not qualify as positive depths; unflagged cells of the water mask are treated as not mapped permanent water. The absence of spurious-depth flags is not proof that the hazard model has no errors. Maintain grid alignment and do not resample masks independently without checking registration.

The flood polygon area is 112.0057 km²; summing feature areas and measuring the dissolved union give equal results within the R comparison tolerance. The flood area share is 14.00039% of the district. The remaining 688.0124 km² lies outside this specific modelled footprint; that does not imply absence of flood hazard.

### 4.4 Network exposure and municipality assignment

1. Apply the vector **Clip** operation to each district network using the final RP100 flood polygon as mask. This retains only the geometrically intersecting portions of network lines, not entire selected features.
2. Save `Freising_Roads_RP100_Exposed.gpkg` and `Freising_Railways_RP100_Exposed.gpkg`.
3. Use **Intersection** with `Freising_Municipalities` for each of the four total/exposed networks. Retain source attributes plus the municipality `name` and `ags`, with overlay prefix `muni_`.
4. Save the four municipality-assigned layers shown below. Boundary crossing splits can increase feature counts; exposure is measured by length rather than feature count.
5. Check geometry validity, CRS, municipality identifiers and consistency of lengths before and after the municipality intersection. Recorded aggregate length checks agree at displayed precision; no complete shared-boundary or duplicate-network topology audit has been demonstrated.

| Network layer | Before municipality intersection | After intersection | R input filename |
|---|---:|---:|---|
| Total roads | 22,219 | 22,502 | `Freising_Roads_By_Municipality.gpkg` |
| Exposed roads | 5,061 | 5,110 | `Freising_Roads_RP100_Exposed_By_Municipality.gpkg` |
| Total railways | 320 | 355 | `Freising_Railways_By_Municipality.gpkg` |
| Exposed railways | 142 | 156 | `Freising_Railways_RP100_Exposed_By_Municipality.gpkg` |

The baseline includes all selected mapped line features, including tagged bridges and tunnels. Separate parallel lines (e.g. carriageways or railway tracks) contribute to mapped line length; these totals are not necessarily unique route kilometres.

## 5. R analytical workflow

### 5.1 Script responsibilities and dependencies

| Script in `05_R/` | Function |
|---|---|
| `01_Setup_and_Data_Import.R` | Loads packages and the seven prepared spatial inputs (district, municipalities, four assigned networks, flood extent). |
| `02_Municipality_Exposure_Analysis.R` | Sources 01, computes lengths and areas, aggregates and joins municipality data, calculates indicators and performs quality checks. |
| `03_Results_Visualization.R` | Sources 02, creates district comparison, municipality rankings, maps and density charts; exports Figures 01–11. |
| `04_Export_Results.R` | Sources 02, writes municipality and district CSV results, flood summary and spatial GeoPackage; checks exported data. |
| `05_Sensitivity_Analysis.R` | Sources 01, compares baseline with tagged bridges/tunnels excluded; exports a CSV and Figure 12. |

### 5.2 Calculation and aggregation

Use `sf::st_length()` on each assigned line feature in the projected CRS; convert metres to kilometres by dividing by 1,000. Use `sf::st_area()` on municipality polygons; convert m² to km² by dividing by 1,000,000.

For each municipality and network type:

- **Total network length (km):** sum of the mapped line lengths within the municipality.
- **Absolute exposure (km):** sum of line lengths that intersect the RP100 flood extent.
- **Relative exposure (%):** 100 × exposed length / total network length.
- **Exposure density (km/km²):** exposed length / entire municipality area.

Aggregate the total and exposed networks independently by official municipality AGS, stored as character data to preserve leading zeroes. Left-join each aggregate to the complete 24-municipality boundary inventory. Replace missing summed lengths with zero. If a municipality has no mapped rail infrastructure, relative railway exposure is undefined and recorded as NA rather than as 0%. Its absolute exposed railway length and exposure density remain zero.

Calculate district-level percentages from the sums of network lengths, not from an unweighted mean of municipal percentages. District exposure density uses the full district area. Permanent water is excluded from the hazard footprint, not from the administrative area denominator.

### 5.3 Baseline results

| Indicator | Roads | Railways |
|---|---:|---:|
| Total mapped length (km) | 2,689.64 | 155.87 |
| Exposed length (km) | 392.25 | 42.98 |
| Relative exposure (%) | 14.58 | 27.58 |
| Exposure density (km/km²) | 0.4903 | 0.0537 |
| Municipalities with mapped network | 24 | 10 |
| Municipalities with positive exposure | 15 | 7 |

Roads account for more exposed line kilometres, but the percentage of mapped rail infrastructure exposed is approximately 1.89 times the road percentage. Freising has the highest absolute and relative exposure for both networks. Hallbergmoos has the highest railway exposure density. The rankings are descriptive, not statistically significant spatial hotspots.

## 6. Bridge and tunnel sensitivity analysis

The baseline is a two-dimensional overlay, which cannot determine whether a bridge deck is above floodwater or whether a tunnel is inundated. To test sensitivity to mapped structure tags, apply the same filter to all four municipality-assigned datasets:

    filter(bridge == "F", tunnel == "F")

The inspected attributes contained no missing values and no feature tagged as both a bridge and a tunnel. Filter both numerator and denominator; exclusion from the exposed network alone would make the indicators inconsistent.

| Network | Baseline total (km) | Baseline exposed (km) | Filtered total (km) | Filtered exposed (km) | Baseline (%) | Filtered (%) | Change (percentage points) |
|---|---:|---:|---:|---:|---:|---:|---:|
| Roads | 2,689.6418 | 392.24789 | 2,668.7505 | 385.30125 | 14.58365 | 14.43751 | −0.14613 |
| Railways | 155.8728 | 42.98208 | 151.4023 | 42.15772 | 27.57510 | 27.84484 | +0.26974 |

The observed district-level changes are smaller than 0.3 percentage points for this particular exclusion test. The railway percentage rises slightly despite a reduction in exposed length because its denominator also decreases. These results indicate limited sensitivity to these recorded structure tags at district level, not general model robustness, municipal-level robustness or proof of actual flood damage. Untagged or inaccurately classified structures remain possible.

## 7. Quality assurance and reproducibility evidence

| Check | Recorded result |
|---|---|
| Municipalities | 24 rows, unique official codes, positive areas |
| Consistent spatial CRS | All seven R inputs and final spatial results use EPSG:25832 |
| Geometry validity | Prepared spatial layers inspected; exported municipality geometry valid |
| Length and percentage checks | All seven municipality QC indicators returned TRUE |
| Undefined rail percentages | 14 NA (no mapped rail network); 10 defined, including 3 zero-exposure municipalities |
| Flood area consistency | Sum and union areas agree; `all.equal` returned TRUE |
| Municipality CSV round-trip | 24 × 11; AGS preserved as text; `all.equal` TRUE |
| District CSV round-trip | 2 × 8; `all.equal` TRUE |
| Flood summary export | File exists; separate CSV round-trip not demonstrated |
| Spatial result round-trip | 24 features, 11 attributes, EPSG:25832, geometry valid; attribute and geometry comparisons TRUE |
| Bridge/tunnel sensitivity | Six QC checks TRUE; `stopifnot` passed; CSV 2 × 12 and read-back comparison TRUE |
| Figure generation | Figures 01–11 regenerated by sourcing script 03; Figure 12 created by script 05 |
| Script rerun | Analysis, export and sensitivity scripts successfully rerun from cleared global workspaces; final corrected visualisation script successfully sourced |
| Software environment | R session information written and file existence confirmed |
| Regional plausibility | Qualitative QGIS comparison with official LfU HQ100; see Section 8 |

The R package build-version warnings for sf, ggplot2 and ggspatial did not prevent successful execution. These are not failed QC checks.

**Reproducibility boundary:** The user reran the R workflow against the saved processed inputs and provided successful console outputs. This technical document reconstructs the recorded QGIS procedure; a fresh raw-data-to-output QGIS replay by an independent person, complete topology audit, and byte-identical output test have not been performed. The saved QGIS project and intermediate layers support traceability but are not an automated processing model.

## 8. Visual flood-extent plausibility check

Connect the Bavarian LfU WMS in QGIS and select the HQ100 hazard area layer, `hwgf_hq100` (not the protected-area layer). Use the same map CRS and extent for both hazard representations.

- **Blue:** official Bavarian HQ100 WMS hazard areas.
- **Orange:** processed JRC RP100 flood footprint, shown at approximately 50% opacity.
- **Black:** district outline; municipality boundaries and labels added for a second context view.

Compare inside Landkreis Freising only: the JRC analytical footprint is clipped to the district, whereas the WMS continues outside it. The principal Isar and Amper river corridors show broad spatial correspondence. Differences are visible: the JRC layer depicts wider/additional inundation in several southern and eastern areas (including parts of Freising, Hallbergmoos and Moosburg's surroundings), while some smaller northern corridors appear in the LfU reference but not the JRC footprint.

Possible explanations include differences in grid resolution, flood modelling, river coverage, terrain, flood defences and treatment of permanent water. The comparison does not establish which mechanism explains any individual discrepancy. No quantitative accuracy metric, official HQ100 vector intersection, observed-event comparison or field validation was performed.

Retain the district-wide and municipality-labelled comparison screenshots in `10_Documentation/Flood_Extent_Plausibility_Check/`, including the supplied `QC01_JRC_RP100_vs_LfU_HQ100_District.png` and `QC03_JRC_RP100_vs_LfU_HQ100_Municipalities.png`. Retain the southern detail screenshot as well if saved. Record that the WMS is a live source, inspected on 20–21 December 2026, and can change over time.

**Interpretation:** suitable for district-scale exploratory screening with explicitly stated model limitations. Do not treat visual correspondence as a formal validation of either model or as evidence that the calculated exposure is equivalent to official HQ100 exposure.

## 9. Output inventory

### Tables — `07_Outputs/02_Tables/`

| Filename | Contents |
|---|---|
| `Freising_Municipality_Exposure_Results.csv` | 24 municipalities × 11 variables; official identifiers, area, length and exposure indicators |
| `Freising_District_Exposure_Summary.csv` | 2 networks × 8 variables |
| `Freising_RP100_Flood_Extent_Summary.csv` | 1 scenario × 6 variables, including permanent-water-exclusion flag |
| `Freising_Bridge_Tunnel_Sensitivity_Results.csv` | 2 networks × 12 variables |

CSV exports use UTF-8 encoding and preserve undefined relative railway exposure as NA. When reading the municipality CSV in R, use `colClasses = c(muni_ags = "character")`.

### Maps and charts — `07_Outputs/01_Figures/`

| Figure | PNG filename |
|---|---|
| 01 | `Fig01_District_Exposure_Comparison.png` |
| 02 | `Fig02_Municipality_Road_Absolute_Exposure.png` |
| 03 | `Fig03_Municipality_Road_Relative_Exposure.png` |
| 04 | `Fig04_Municipality_Railway_Absolute_Exposure.png` |
| 05 | `Fig05_Municipality_Railway_Relative_Exposure.png` |
| 06 | `Fig06_RP100_Flood_Extent_Map.png` |
| 07 | `Fig07_Transport_Infrastructure_Exposure_Map.png` |
| 08 | `Fig08_Municipality_Road_Relative_Exposure_Map.png` |
| 09 | `Fig09_Municipality_Railway_Relative_Exposure_Map.png` |
| 10 | `Fig10_Municipality_Road_Exposure_Density.png` |
| 11 | `Fig11_Municipality_Railway_Exposure_Density.png` |
| 12 | `Fig12_Bridge_Tunnel_Sensitivity_Analysis.png` |

All figures are PNG exports at 300 dpi. Railway ranking charts omit municipalities without mapped railways. The railway relative-exposure choropleth distinguishes undefined values (grey) from a defined zero percentage. The flood map is rebuilt from its base object before adding cartographic elements to prevent accumulated layers during repeated execution.

### Spatial results — `07_Outputs/03_Spatial/`

`Freising_Municipality_Exposure_Results.gpkg`, layer `Freising_Municipality_Exposure_Results`: 24 multipolygon features with 11 result attributes, EPSG:25832. Joins are made by AGS. Undefined rail percentages are represented as NULL in the spatial layer.

## 10. Reproducing the R outputs

These steps are for a future user or reviewer; there is no need to rerun them now if the existing outputs are complete.

1. Open `P01_Bavaria_Climate_Risk.Rproj` at the project root in RStudio. Ensure all seven required processed GeoPackages are under `03_Data/02_Processed/`.
2. Install missing R packages once (not during every analytical run).

   ```r
   packages <- c("sf", "dplyr", "ggplot2", "ggspatial")
   missing <- setdiff(packages, rownames(installed.packages()))
   if (length(missing) > 0) install.packages(missing)
   ```

3. In a fresh R session, from the project root, run:

   ```r
   source("05_R/03_Results_Visualization.R")
   source("05_R/04_Export_Results.R")
   source("05_R/05_Sensitivity_Analysis.R")
   ```

   These scripts call their prerequisites. Scripts 01 and 02 can also be run separately for inspection. Re-running intentionally regenerates named outputs, including replacing the municipality results layer in its GeoPackage. Close any application holding that output file open, and back up manually edited results before regeneration.

4. Inspect the console QC results and confirm the presence of the four CSV tables, twelve PNG figures and one spatial results GeoPackage.
5. Use the existing `R_Session_Info.txt` as a reference for versions. Record a new session-information file for a new reproducibility run rather than silently replacing the initial record.

## 11. Limitations and future improvements

- **Hazard uncertainty:** the JRC continental-scale grid cannot represent every local hydraulic feature or small watercourse. Results depend on the chosen model, return period and water-mask treatment. Flood defences and vertical infrastructure exposure have not been independently evaluated.
- **Network-data uncertainty:** OSM coverage and classifications can vary. Separate mapped line features affect measured lengths; no complete source duplicate audit or independent position/completeness assessment has been conducted.
- **Spatial aggregation:** municipal boundaries and areas influence rankings and density. Aggregate length checks do not prove absence of all boundary artifacts.
- **Exposure versus risk:** line–polygon intersection does not measure flood depth relative to the transport surface, structural vulnerability, transport service interruptions, detours or economic consequences.
- **Time and scenarios:** only one modelled RP100 scenario is analysed. No future-climate comparison, other return periods or observed-flood validation is included.
- **Reproduction and publication:** preserve raw source versions, intermediate files, processing settings, scripts, session information and attribution. Before a public repository release, review the data licences and any redistribution conditions, exclude oversized raw datasets as appropriate, and check relative references and public-facing metadata.

Priority follow-up work: confirm the outstanding source snapshots and retained metadata; review remaining coverage and duplicate checks; independently reproduce the full raw-data-to-output workflow. A later scientific extension could quantify agreement with analysis-ready official flood polygons and assess alternative scenarios, structure elevations and network disruption.

## 12. Source and supporting-document references

- Bavarian Surveying Administration, ALKIS administrative boundaries: https://geodaten.bayern.de/odd/m/4/verwaltung/alkis-verwaltung.zip
- Geofabrik Oberbayern extract: https://download.geofabrik.de/europe/germany/bayern/oberbayern/index.html
- OpenStreetMap attribution and licence: https://www.openstreetmap.org/copyright
- JRC flood hazard dataset (v3.1.1): https://doi.org/10.2905/1D128B6C-A4EE-4858-9E34-6210707F3C81
- JRC raster repository and auxiliary files: https://jeodpp.jrc.ec.europa.eu/ftp/jrc-opendata/CEMS-EFAS/flood_hazard/
- LfU official flood hazard WMS service metadata: https://www.lfu.bayern.de/umweltdaten/geodatendienste/index_detail.htm?id=4cab2c12-fa7e-49c3-97ba-f4f33af3a598&profil=WMS
- LfU WMS connection: https://www.lfu.bayern.de/gdi/wms/wasser/ueberschwemmungsgebiete?
- Project literature and design basis: `P01_Stage_02_7_Literature_Synthesis_and_Methodology.md`.
- Project provenance workbook: `P01_Data_Inventory_and_Metadata.xlsx`.
- Project evidence: the recorded R console results, saved output files, QGIS comparison screenshots, and R session-information text.

---

**Documentation status:** implemented analytical workflow recorded from project execution evidence. Final analytical report, metadata revision and public repository release remain separate deliverables.
