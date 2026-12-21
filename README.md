# Flood exposure of road and railway infrastructure in Landkreis Freising

**A geospatial screening study of modelled river flooding in Bavaria, Germany**

Md. Towfikul Islam · MSc Climate Change Management student, Hochschule Weihenstephan-Triesdorf (HSWT) · Independent portfolio project P01 · December 2026

This project examines how much of the mapped road and railway network in Landkreis Freising intersects the modelled 100-year river-flood extent (RP100). I used QGIS to prepare the spatial layers and R to calculate exposure across the district and its 24 municipalities. The aim was to develop a transparent, repeatable approach that could be adapted to other districts.

![Transport infrastructure and modelled river-flood exposure](07_Outputs/01_Figures/Fig07_Transport_Infrastructure_Exposure_Map.png)

*Modelled horizontal overlap, not confirmed infrastructure inundation. Data: © OpenStreetMap contributors ([ODbL](https://www.openstreetmap.org/copyright)); European Union, 1995–2026 / JRC–Copernicus EMS ([ODbL](https://opendatacommons.org/licenses/odbl/1-0/)); Bayerische Vermessungsverwaltung – www.geodaten.bayern.de (data modified, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/)). See [data sources and licensing](DATA_SOURCES.md).*

## Findings

The modelled flood footprint covers **112.01 km²**, or **14.00%** of the district's 800.02 km².

| RP100 indicator | Roads | Railways |
|---|---:|---:|
| Total mapped length (km) | 2,689.64 | 155.87 |
| Exposed length (km) | 392.25 | 42.98 |
| Relative exposure (%) | 14.58 | 27.58 |
| Exposed length per district area (km/km²) | 0.4903 | 0.0537 |
| Municipalities with mapped network | 24 | 10 |
| Municipalities with positive overlap | 15 | 7 |

Roads have substantially more exposed kilometres, while the railway network has a higher proportion of its mapped length within the modelled flood footprint. Freising has the highest absolute and relative exposure for both networks. Hallbergmoos has the highest railway exposure density.

![Comparison of baseline and structure-exclusion scenarios](07_Outputs/01_Figures/Fig12_Bridge_Tunnel_Sensitivity_Analysis.png)

*Sensitivity test: road exposure changes from 14.58% to 14.44% (−0.146 percentage points) and railway exposure from 27.58% to 27.84% (+0.270 percentage points). These small district-level changes do not validate the classification of every road or railway structure.*

For more detail, see the [final report](08_Reports/P01_Freising_Transport_Flood_Exposure_Report.pdf), [figures](07_Outputs/01_Figures/README.md) and [municipality results](07_Outputs/02_Tables/Freising_Municipality_Exposure_Results.csv).

## Method

1. **Study area:** select Landkreis Freising and its constituent 24 municipalities using official administrative identifiers.
2. **Infrastructure:** select 15 OSM road classes and the railway class rail; clip each inventory to the district.
3. **Hazard:** use the JRC modelled RP100 depth grid (v3.1.1); retain positive-depth cells outside mapped permanent water, polygonise the mask and clip it to the district.
4. **Overlay:** intersect the road and railway networks with the flood footprint and assign line fragments to municipalities. Retain the actual length within the hazard, not whole features that merely touch it.
5. **Indicators:** aggregate lengths in R and calculate absolute exposure (km), exposed share (%) and exposed length per administrative area (km/km²).
6. **Checks:** assess geometry/CRS and length consistency, verify exports, test bridge/tunnel exclusion and compare the JRC footprint visually with the official Bavarian HQ100 web map.

The projected analysis CRS is ETRS89 / UTM zone 32N (EPSG:25832). Relative exposure is undefined (NA) in the 14 municipalities without mapped railway lines. A zero value instead indicates mapped railway infrastructure with no detected overlap. Length is mapped line length, not necessarily unique route length.

The [technical workflow](10_Documentation/P01_Technical_Workflow.md) explains the algorithms, input selections, formulas, QA checks and limitations. The [data inventory](03_Data/03_Metadata/P01_Data_Inventory_and_Metadata.xlsx) retains the source details and open quality checks.

## Reproduce the analysis

The repository includes the seven prepared spatial inputs needed by the R scripts. The original, large source downloads and intermediate files are not included. Acquisition links and processing details are provided in [DATA_SOURCES.md](DATA_SOURCES.md) and the technical workflow.

**Software:** the analysis was run with R 4.6.1 and QGIS 3.44.12. R packages: sf, dplyr, ggplot2, ggspatial. See [R session information](10_Documentation/R_Session_Info.txt) for recorded package versions and spatial library versions.

1. Download or clone the repository. In RStudio, open the repository directory as your working directory (not the 05_R subfolder).
2. If the packages are missing, install them once:

   ~~~r
   install.packages(c("sf", "dplyr", "ggplot2", "ggspatial"))
   ~~~

3. Run these three commands from the repository root:

   ~~~r
   source("05_R/03_Results_Visualization.R")
   source("05_R/04_Export_Results.R")
   source("05_R/05_Sensitivity_Analysis.R")
   ~~~

   The first two scripts call the setup and municipality analysis scripts as needed; the sensitivity script sources setup directly. These commands regenerate the outputs and can overwrite the existing figures, tables and municipality results layer. Use a disposable working copy if you want to preserve the published outputs. No manual GIS operation is required to reproduce the R indicators from the provided processed inputs.

4. In QGIS, open [the reduced publication project](04_QGIS/P01_Flood_Exposure_Freising_Publication.qgz) to inspect the eight local spatial layers. The original LfU live WMS is not required for opening this copy. [Visual comparison evidence and credits](10_Documentation/Flood_Extent_Plausibility_Check/README.md) explain how the optional official reference was used.

The author reran the original R scripts from the saved processed inputs and recorded successful checks and matching CSV/GeoPackage exports. The full raw-data-to-output QGIS workflow has not been independently rerun. The reduced QGIS project has been checked for local source references; a graphical opening check is still required on the author's machine before release.

## Repository contents

| Path | Contents |
|---|---|
| 03_Data/02_Processed/ | Seven prepared GeoPackages; [dataset-specific licences](03_Data/02_Processed/README.md) |
| 03_Data/03_Metadata/ | Data inventory and metadata |
| 04_QGIS/ | Reduced QGIS project |
| 05_R/ | Five original analytical scripts |
| 07_Outputs/01_Figures/ | Twelve original maps and charts |
| 07_Outputs/02_Tables/ | Four original CSV result tables |
| 07_Outputs/03_Spatial/ | Municipality exposure GeoPackage |
| 08_Reports/ | Final analytical report (PDF) |
| 10_Documentation/ | Workflow, session information, qualitative flood-map comparison |

## Interpretation and limitations

The JRC RP100 model is a broad-scale river-flood hazard product, not an official Bavarian hazard map or a flood-event observation. The visual comparison with LfU HQ100 shows broad agreement along the principal river corridors but local differences in extent. This was a qualitative plausibility check, not a quantitative validation.

The analysis does not measure flooding at road or track level, structural damage, disruption, network criticality or future climate change impacts. Bridges and tunnels are tested using OSM tags, and network completeness, parallel tracks/carriageways and coarse model resolution remain important limitations. The output is useful for prioritising more detailed investigation, not making operational or engineering safety decisions.

## Citation and licensing

If you use this project, please cite Md. Towfikul Islam (2026), *Geospatial assessment of transport infrastructure exposure to river flooding in Landkreis Freising*, P01, version 1.0.0. See [CITATION.cff](CITATION.cff) for citation metadata.

The original R scripts are available under the [MIT licence](LICENSE). Spatial inputs and derived databases have their own licensing obligations; the code licence does not apply to third-party data, the maps or the report. Refer to [DATA_SOURCES.md](DATA_SOURCES.md) for attribution and redistribution terms.
