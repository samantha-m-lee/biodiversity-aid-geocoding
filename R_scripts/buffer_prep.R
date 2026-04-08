#Create buffers and prepare data for buffer analysis
#Input: Colombia PAs shapefiles
#Output: 1 km, 5 km, 10 km and 30 km buffers in EPSG:3116, with split versions of pre and post 2014

library(sf)
library(tidyverse)

### CREATING BUFFERS AROUND PAs

pas_colombia <- st_read("data/WDPA/reproj_all_pas_col.shp")
pas_colombia_to2014 <- st_read("data/WDPA/pas_colombia_to2014.shp")
pas_colombia_post2014 <- st_read("data/WDPA/pas_colombia_post2014.shp")

###ALL PROJECTS

#Buffers of 1, 5, 10 and 30 km (all projects)
pas_buff_1000m <- st_buffer(pas_colombia, 1000)
pas_buff_5km <- st_buffer(pas_colombia, 5000)
pas_buff_10km <- st_buffer(pas_colombia, 10000)
pas_buff_30km <- st_buffer(pas_colombia, 30000)

#Exporting (all projects) buffers
st_write(pas_buff_1000m, "gis/Buffers/pas_buff_1000m.shp")
st_write(pas_buff_5km, "gis/Buffers/pas_buff_5000m.shp")
st_write(pas_buff_10km, "gis/Buffers/pas_buff_10km.shp")
st_write(pas_buff_30km, "gis/Buffers/pas_buff_30km.shp")

###TO 2014 SUBSET

#Buffers of 1, 5, and 10 (projects to 2014)
pasto2014_buff_1000m <- st_buffer(pas_colombia_to2014, 1000)
pasto2014_buff_5km <- st_buffer(pas_colombia_to2014, 5000)
pasto2014_buff_10km <- st_buffer(pas_colombia_to2014, 10000)

#Reproject to 3116 (projects to 2014)
pasto2014_buff_1000m_reproj <- st_transform(pasto2014_buff_1000m, crs = 3116)
pasto2014_buff_5km_reproj <- st_transform(pasto2014_buff_5km, crs = 3116)
pasto2014_buff_10km_reproj <- st_transform(pasto2014_buff_10km, crs = 3116)

#Exporting (projects to 2014) buffers
st_write(pasto2014_buff_1000m_reproj, "gis/Buffers/pasto2014_buff_1000m.shp")
st_write(pasto2014_buff_5km_reproj, "gis/Buffers/pasto2014_buff_5km.shp")
st_write(pasto2014_buff_10km_reproj, "gis/Buffers/pasto2014_buff_10km.shp")

###POST 2014 SUBSET

#Buffers of 1, 5, and 10 (projects post 2014)
paspost2014_buff_1000m <- st_buffer(pas_colombia_post2014, 1000)
paspost2014_buff_5km <- st_buffer(pas_colombia_post2014, 5000)
paspost2014_buff_10km <- st_buffer(pas_colombia_post2014, 10000)

#Reproject to 3116 (projects post 2014)
paspost2014_buff_1000m_reproj <- st_transform(paspost2014_buff_1000m, crs = 3116)
paspost2014_buff_5km_reproj <- st_transform(paspost2014_buff_5km, crs = 3116)
paspost2014_buff_10km_reproj <- st_transform(paspost2014_buff_10km, crs = 3116)

#Exporting (projects post 2014) buffers
st_write(paspost2014_buff_1000m_reproj, "gis/Buffers/paspost2014_buff_1000m.shp")
st_write(paspost2014_buff_5km_reproj, "gis/Buffers/paspost2014_buff_5km.shp")
st_write(paspost2014_buff_10km_reproj, "gis/Buffers/paspost2014_buff_10km.shp")

### PREPARING geocoded projects (removing excess information, reprojecting)

proj_locations <- st_read("gis/projects_3116projection/proj_locations.shp")

#Remove excess information from csvs for analysis
all_proj <- read_csv("data/COL_geocoded/projects_w_locations.csv")
biodiv1 <- read_csv("data/COL_geocoded/cat_bio_1.csv")
biodiv1_2 <- read_csv("data/COL_geocoded/cat_bio_1_or_2.csv")

all_proj_renamed <- rename(all_proj, Project_ID = project_id)

columns_to_keep <- c("Project_ID","project_location_id","latitude","longitude")
all_proj_modif <- subset(all_proj_renamed, select = columns_to_keep)
biodiv1_modif <- subset(biodiv1, select = columns_to_keep)
biodiv1_2_modif <- subset(biodiv1_2 , select = columns_to_keep)

#Export to new csvs
write_csv(all_proj_modif, "data/COL_geocoded/simplified_all_projects.csv")
write_csv(biodiv1_modif, "data/COL_geocoded/simplified_bio1.csv")
write_csv(biodiv1_2_modif, "data/COL_geocoded/simplified_bio1_2.csv")

#Import as .shps
all_proj_geo <- st_read("data/COL_geocoded/simplified_all_projects.csv",
                        options = c("X_POSSIBLE_NAMES=longitude",
                                    "Y_POSSIBLE_NAMES=latitude"),
                        crs = 4326)
biodiv1_geo <- st_read("data/COL_geocoded/simplified_bio1.csv",
                        options = c("X_POSSIBLE_NAMES=longitude",
                                    "Y_POSSIBLE_NAMES=latitude"),
                        crs = 4326)
biodiv1_2geo <- st_read("data/COL_geocoded/simplified_bio1_2.csv",
                       options = c("X_POSSIBLE_NAMES=longitude",
                                   "Y_POSSIBLE_NAMES=latitude"),
                       crs = 4326)

#Reproject to projected CRS (EPSG:3116 (MAGNA-SIRGAS / Colombia Bogota zone))
all_proj_geo_reproj <- st_transform(all_proj_geo, crs = 3116)
biodiv1_geo_reproj <- st_transform(biodiv1_geo, crs = 3116)
biodiv1_2geo_repoj <- st_transform(biodiv1_2geo, crs = 3116)

#Save as shapefiles
st_write(all_proj_geo_reproj, "gis/projects_3116projection/all_proj_3116.shp")
st_write(biodiv1_geo_reproj, "gis/projects_3116projection/bio1_3116.shp")
st_write(biodiv1_2geo_repoj, "gis/projects_3116projection/bio1_2_3116.shp")