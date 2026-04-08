#Join shp of projects with precision code for visualization
# Input: Shapefiles of projects
# Output: Shapefiles with precision codes in attribute tables


library(sf)
library(tidyverse)

# Load the tagged GeoPackage
tagged <- st_read("gis/projects_tagged_buffer/to2014_tagged.gpkg",
                  layer = "biodiversity_points")

# Check column names to confirm location_id field name
names(tagged)

# Load projects with locations
projects_w_location <- read_csv("data/COL_geocoded/projects_w_locations.csv") %>%
  rename_with(tolower)

# Join precision code by location_id
tagged_with_precision <- tagged %>%
  left_join(
    projects_w_location %>% select(project_location_id, precision_code),
    by = c("location_id" = "project_location_id")
  )

# Check join worked
table(tagged_with_precision$precision_code, useNA = "always")

# Export
st_write(tagged_with_precision, 
         "gis/projects_tagged_buffer/to2014_tagged_precision.gpkg",
         layer = "biodiversity_points",
         delete_layer = TRUE)


#SAME FOR ALL PROJECTS LAYER
all_proj <- st_read("gis/projects_3116projection/all_proj_3116.shp")

all_proj_with_precision <- all_proj %>%
  left_join(
    projects_w_location %>% select(project_location_id, precision_code),
    by = c("prjct__" = "project_location_id")
  )

# Check join worked
table(all_proj_with_precision$precision_code, useNA = "always")

# Export
st_write(all_proj_with_precision,
         "gis/projects_3116projection/all_proj_3116_precision.shp",
         delete_layer = TRUE)

bogota <- st_sfc(st_point(c(-74.0817, 4.7110)), crs = 4326) %>%
  st_transform(3116) %>%
  st_sf(name = "Bogotá")

st_write(bogota, "gis/bogota.gpkg", delete_layer = TRUE)