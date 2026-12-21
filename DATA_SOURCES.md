# Data sources, provenance and licences

Provider licence notices were reviewed on 21 December 2026. Data versions were recorded during the December 2026 analysis; exact raw ALKIS revision and OSM snapshot time have not been independently confirmed. The provided processed GeoPackages are the inputs used by the R scripts. Source download endpoints may serve newer data.

## Source datasets

| ID | Provider and product | Access / provenance | Original licence |
|---|---|---|---|
| D001 | Bayerische Vermessungsverwaltung, ALKIS Verwaltungsgebiete | [Download ZIP](https://geodaten.bayern.de/odd/m/4/verwaltung/alkis-verwaltung.zip); [OpenData portal](https://geodaten.bayern.de/opengeodata/). Retrieved 20 Dec 2026; source file VerwaltungsEinheit.shp. District and municipality selections transformed into project layers. | [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/); [provider terms](https://geodaten.bayern.de/odd/m/3/html/nutzungsbedingungen.html) |
| D002 | © OpenStreetMap contributors; Geofabrik Oberbayern public extract | [Geofabrik catalogue](https://download.geofabrik.de/europe/germany/bayern/oberbayern/index.html); recorded archive name oberbayern-261219-free.gpkg, 19 Dec 2026 inferred from filename, retrieved 20 Dec. Extracted layers gis_osm_roads_free and gis_osm_railways_free. | [ODbL 1.0](https://opendatacommons.org/licenses/odbl/1-0/); [OSM credit and licence](https://www.openstreetmap.org/copyright) |
| D003 | European Commission JRC / Copernicus Emergency Management Service, *River flood hazard maps for Europe and the Mediterranean Basin region*, version 3.1.1 | [Catalogue and citation](https://data.jrc.ec.europa.eu/dataset/1d128b6c-a4ee-4858-9e34-6210707f3c81); [DOI](https://doi.org/10.2905/1D128B6C-A4EE-4858-9E34-6210707F3C81); [data repository](https://jeodpp.jrc.ec.europa.eu/ftp/jrc-opendata/CEMS-EFAS/flood_hazard/) (RP100, permanent water, spurious depth files below). Retrieved 20 Dec. | [ODbL 1.0](https://opendatacommons.org/licenses/odbl/1-0/); [provider copyright statement](https://jeodpp.jrc.ec.europa.eu/ftp/jrc-opendata/CEMS-EFAS/flood_hazard/copyright.txt) |
| S001 | Bayerisches Landesamt für Umwelt, official Hochwassergefahrenflächen HQ100 (WMS, layer hwgf_hq100) | [WMS catalogue and terms](https://www.lfu.bayern.de/umweltdaten/geodatendienste/index_detail.htm?id=4cab2c12-fa7e-49c3-97ba-f4f33af3a598&profil=WMS); [service endpoint](https://www.lfu.bayern.de/gdi/wms/wasser/ueberschwemmungsgebiete?). Inspected 20–21 Dec 2026; comparison only. | [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) |

**Attribution notices**

- Geobasisdaten: Bayerische Vermessungsverwaltung – www.geodaten.bayern.de (Daten verändert), CC BY 4.0.
- © OpenStreetMap contributors. Data extracted by Geofabrik GmbH, modified through class selection, projection, clipping, and overlay. ODbL 1.0: https://www.openstreetmap.org/copyright.
- © European Union, 1995–2026. JRC/Copernicus EMS river flood hazard dataset (modified: RP100 positive-depth masking, permanent-water exclusion, polygonisation, reprojection, district clipping and overlay). ODbL 1.0.
- Datenquelle: Bayerisches Landesamt für Umwelt, www.lfu.bayern.de, CC BY 4.0. HQ100 WMS imagery appears only in the comparison screenshots; it is overlaid with the processed JRC footprint and ALKIS boundaries.

JRC dataset citation: Baugh, C.; Colonese, J.; D'Angelo, C.; Dottori, F.; Neal, J.; Prudhomme, C.; Salamon, P. (2024). *River flood hazard maps for Europe and the Mediterranean Basin region*. European Commission, Joint Research Centre [Dataset]. https://doi.org/10.2905/1D128B6C-A4EE-4858-9E34-6210707F3C81.

## Acquisition and preparation

- D001: obtain the ALKIS archive, extract the administrative layer and select the district and municipalities with the identifiers in the [technical workflow](10_Documentation/P01_Technical_Workflow.md).
- D002: obtain the public Oberbayern GeoPackage extract from Geofabrik. Use the original recorded snapshot if obtainable; a current extract may not reproduce identical lengths.
- D003: download [RP100 depth](https://jeodpp.jrc.ec.europa.eu/ftp/jrc-opendata/CEMS-EFAS/flood_hazard/Europe_RP100_filled_depth.tif), [permanent water](https://jeodpp.jrc.ec.europa.eu/ftp/jrc-opendata/CEMS-EFAS/flood_hazard/Europe_permanent_water_bodies.tif) and [spurious depth](https://jeodpp.jrc.ec.europa.eu/ftp/jrc-opendata/CEMS-EFAS/flood_hazard/Europe_spurious_depth_areas.tif). Consult the [provider README](https://jeodpp.jrc.ec.europa.eu/ftp/jrc-opendata/CEMS-EFAS/flood_hazard/README.txt) for version and semantics.
- S001: use the WMS URL above in QGIS; select hwgf_hq100. A live WMS may change and is not an analytical vector geometry source for this project.

Keep the raw files in a private working copy. Follow the workflow to recreate the masking and vector processing steps. The published R input layers are already prepared, so downloading the large raw datasets is not required for the R stage.

## File-specific distribution notices

MIT applies to the original R code only. It cannot replace third-party licences or the ODbL obligations for modified databases. All eight GeoPackages are machine-readable, and the seven input layers are supplied alongside the outputs to make the data underlying the produced maps available.

| Dataset(s) | Distribution terms and provenance |
|---|---|
| Freising_District.gpkg, Freising_Municipalities.gpkg | ALKIS derivative subsets under CC BY 4.0; retain the specified ALKIS attribution and note the selection/modifications. |
| Freising_Roads_By_Municipality.gpkg, Freising_Railways_By_Municipality.gpkg | Derived OSM line databases with ALKIS municipality assignments; ODbL 1.0 applies to the derivative databases, with CC BY 4.0 attribution preserved for the incorporated ALKIS material. |
| Freising_RP100_Flood_Extent.gpkg | Derived JRC hazard database clipped using ALKIS boundary; ODbL 1.0 applies to the derivative database, with ALKIS attribution preserved. |
| Freising_Roads_RP100_Exposed_By_Municipality.gpkg, Freising_Railways_RP100_Exposed_By_Municipality.gpkg | Derived spatial intersection databases using OSM, JRC and ALKIS; ODbL 1.0 applies to the derived databases, with CC BY 4.0 attribution preserved for the ALKIS material. |
| Freising_Municipality_Exposure_Results.gpkg in 07_Outputs/03_Spatial | Aggregated exposure attributes joined to modified ALKIS geometry. Distributed as an ODbL 1.0 derivative database for the applicable database rights; ALKIS geometry remains subject to CC BY 4.0 attribution. |
| Four CSV tables | Derived aggregate results. Credits to all analytical inputs must be retained. Where database rights apply, the derived tables are made available on ODbL 1.0 terms; underlying processed databases and methods are supplied. |
| Twelve PNG figures and report PDF | Produced analytical works. Third-party source attributions and the availability of the underlying derived databases must be preserved; no MIT licence is granted to the report or maps. |
| Two plausibility-check screenshots | Comparative images use modified JRC/ALKIS and LfU images; retain CC BY 4.0 LfU and ALKIS credit and the JRC ODbL source credit. See the accompanying caption file. |

ODbL full legal text: https://opendatacommons.org/licenses/odbl/1-0/ (especially §§4.2–4.6). It requires retaining licence/attribution notices and sharing applicable derivative databases or the changes needed to recreate them when publicly using derived databases or their produced works. CC BY full text: https://creativecommons.org/licenses/by/4.0/legalcode (retain credits, link the licence, identify modifications). The separate sources retain their original terms. No provider endorses this independent portfolio analysis.

These notices document the source permissions and the intended public distribution structure; they are not a formal legal opinion. Exact archived source files and any accompanying acquisition-specific notices should also be retained by the author. All datasets and results are provided without a claim of accuracy or fitness for operational decisions.
