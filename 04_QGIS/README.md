# QGIS publication project

Open P01_Flood_Exposure_Freising_Publication.qgz using QGIS 3.44.12 or a compatible version. The project is a reduced copy of the original working project, preserving its map styles and relative paths to the seven prepared inputs plus the municipality results layer. The default layer selection shows the district and municipality boundaries and modelled flood polygons. Toggle the road, rail and municipality-results layers to inspect them.

The original project contained raw and intermediate layers that are not distributed. Those references, computer metadata and the live LfU WMS have been removed from this publication copy. The relative file paths and layer identifiers have been checked, but the revised project still needs to be opened in QGIS before public release.

To recreate the optional official comparison, add the LfU WMS connection from [DATA_SOURCES.md](../DATA_SOURCES.md), select hwgf_hq100, and compare the layer with the processed JRC flood extent. The [original screenshots](../10_Documentation/Flood_Extent_Plausibility_Check/README.md) document the qualitative check. Keep these data attributions if using or exporting maps from the project.
