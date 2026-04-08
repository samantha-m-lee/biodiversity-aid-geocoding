# Cleaning data from original downloads
# Input: WDPA Shapefiles of Colombia PAs, AidData CSVs of Colombia geocoded data with projects and locations
# Output: Unified Shapefiles of Colombia PAs and broken down options for analysis; combined CSVs and 
#         Shapefiles of Colombia projects
# * Note: This script was also used to generate the list of biodiversity-related projects from AidData
#         and export them as Shapefiles

library(sf)
library(tidyverse)

### Preparing WDPA protected area files

#Load shapefiles for protected areas boundaries of Colombia - they were provided in three separate files due to large number
pas_col_1 <- st_read("data/WDPA/original_WDPA/COL_PA_SHP1/WDPA_WDOECM_Oct2025_Public_COL_shp-polygons.shp")
pas_col_2 <- st_read("data/WDPA/original_WDPA/COL_PA_SHP2/WDPA_WDOECM_Oct2025_Public_COL_shp-polygons.shp")
pas_col_3 <- st_read("data/WDPA/original_WDPA/COL_PA_SHP3/WDPA_WDOECM_Oct2025_Public_COL_shp-polygons.shp")

#Combine PA boundaries into single shapefile
pas_col <- do.call("rbind", list(pas_col_1, pas_col_2, pas_col_3))

#Reproject to projected CRS (EPSG:3116 (MAGNA-SIRGAS / Colombia Bogota zone)
reproj_pas_col <- st_transform(pas_col, crs = 3116)

#Remove marine-only PAs
terr_pas_col <- subset(reproj_pas_col, MARINE < 2)

#Divide PAs into two lists pre-2015, post-2015
pas_colombia_post2014 <- subset(reproj_pas_col, STATUS_YR > 2014)
pas_colombia_to2014 <- subset(reproj_pas_col, STATUS_YR < 2015)

#Export PA data as shp
st_write(terr_pas_col, "data/WDPA/terr_pas_col.shp") #only terrestrial
st_write(pas_colombia_post2014, "data/WDPA/pas_colombia_post2014.shp") #only after 2014
st_write(pas_colombia_to2014, "data/WDPA/pas_colombia_to2014.shp") #only to 2014
st_write(reproj_pas_col, "data/WDPA/all_pas_col.shp")

### Preparing AidData projects

#Load spreadsheets of project information from AidData
aid_locations <- read_csv("data/COL_geocoded/original_files/locations.csv")
project_info <- read_csv("data/COL_geocoded/original_files/projects.csv")

#Combine project data into single table with location and other attributes
aid_projects <- full_join(aid_locations, project_info, by = "project_id")

#Export aid_projects to new csv
write.csv(aid_projects, "data/COL_geocoded/projects_w_locations.csv")

#Re-import aid_projects as spatial data
geo_projects <- st_read("data/COL_geocoded/projects_w_locations.csv",
        options = c("X_POSSIBLE_NAMES=longitude",
                    "Y_POSSIBLE_NAMES=latitude"),
                    crs = 4326)
bio_1_short <- st_read("data/COL_geocoded/cat_bio_1.csv",
                        options = c("X_POSSIBLE_NAMES=longitude",
                                    "Y_POSSIBLE_NAMES=latitude"),
                        crs = 4326)
bio_1_2_short <- st_read("data/COL_geocoded/cat_bio_1_or_2.csv",
                        options = c("X_POSSIBLE_NAMES=longitude",
                                    "Y_POSSIBLE_NAMES=latitude"),
                        crs = 4326)

#Need to shorten names of columns bc shapefile character limitations
short_geo_projects <- rename(
    geo_projects,
    trans_st_yr = transactions_start_year,
    trans_ed_yr = transactions_end_year)
bio_1_short <- rename(
  geo_projects,
  trans_st_yr = transactions_start_year,
  trans_ed_yr = transactions_end_year)
bio_1_2_short <- rename(
  geo_projects,
  trans_st_yr = transactions_start_year,
  trans_ed_yr = transactions_end_year)

#Reproject to projected CRS (EPSG:3116 (MAGNA-SIRGAS / Colombia Bogota zone))
proj_locations_3116 <- st_transform(short_geo_projects, crs = 3116)
bio_1_3116 <- st_transform(bio_1_short, crs = 3116)
bio_1_2_3116 <- st_transform(bio_1_2_short, crs = 3116)

#Export files
st_write(proj_locations_3116, "gis/projects_3116projection/proj_locations.shp")
st_write(bio_1_3116, "gis/projects_3116projection/bio1.shp")
st_write(bio_1_2_3116, "gis/projects_3116projection/bio1_2.shp")