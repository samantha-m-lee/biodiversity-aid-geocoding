# Check how many points from bio1 and bio1_2 fall inside of each buffer (Only PAs up to 2014)
# Input: Project lists as points in EPSG:3116, buffers for PAs created before 2014 in EPSG:3116
# Output: Visualizations of projects in/out of buffers as absolute values and percentages

library(sf)
library(dplyr)
library(tidyverse)

### PREP project data

#Load shapefiles
bio1 <- st_read("gis/projects_3116projection/bio1_3116.shp")
bio1_2 <- st_read("gis/projects_3116projection/bio1_2_3116.shp")

#Prep for stats calculations
n_bio1 <- nrow(bio1)
n_bio1_2 <- nrow(bio1_2)

### ALL PAs (independent of year)

#List buffers
buffers <- list(
  buff1km = st_read("gis/buffers/pasto2014_buff_1000m.shp"),
  buff5km = st_read("gis/buffers/pasto2014_buff_5km.shp"),
  buff10km = st_read("gis/buffers/pasto2014_buff_10km.shp")
)

#Count how many points are within each buffer
results <- lapply(names(buffers), function(name) {
  buf <- buffers[[name]]
  
  bio1_join <- st_join(bio1, buf, join = st_within, left = FALSE) %>%
    distinct(geometry, .keep_all = TRUE)
  
  bio1_2_join <- st_join(bio1_2, buf, join = st_within, left = FALSE) %>%
    distinct(geometry, .keep_all = TRUE)
  
  count_bio1 <- nrow(bio1_join)
  count_bio1_2 <- nrow(bio1_2_join)
  
  data.frame(
    Buffer = name,
    Biodiversity_Projects = nrow(bio1_join),
    Possibly_Biodiversity_Projects = nrow(bio1_2_join),
    Extra_points = nrow(bio1_2_join) - nrow(bio1_join),
    Pct_bio1 = round(100 * count_bio1 / n_bio1, 1),
    Pct_bio1_2 = round(100 * count_bio1_2 / n_bio1_2, 1)
  )
}) %>%
  bind_rows()

#Add n as attributes
attr(results, "n_bio1") <- n_bio1
attr(results, "n_bio1_2") <- n_bio1_2

#Convert from wide to long format
results_long <- results %>%
  pivot_longer(
    cols = c("Biodiversity_Projects", "Possibly_Biodiversity_Projects"),
    names_to = "Category",
    values_to = "Count"
  ) %>%
  mutate(Buffer = factor(Buffer, levels = c("buff1km", "buff5km", "buff10km")))

#Plot
ggplot(results_long, aes(x = Buffer, y = Count, fill = Category)) +
  geom_col(position = "dodge") +
  labs(
    title = "Number of biodiversity points within each buffer (to 2014)",
    subtitle = paste0("n = ", n_bio1, " (Definitely Biodiversity), n = ", n_bio1_2, "(Possibly Biodiversity)"),
    x = "Buffer distance",
    y = "Count of points",
    fill = "Dataset"
  ) +
  theme_minimal(base_size = 14) +
  scale_fill_manual(
    values = c("Biodiversity_Projects" = "#06402B", "Possibly_Biodiversity_Projects" = "#96D9C0"),
    labels = c("Definitely Biodiversity-Related Projects", "Possibly Biodiversity-Related Projects")
  )

# Convert to long format for percentages
results_pct_long <- results %>%
  select(Buffer, Pct_bio1, Pct_bio1_2) %>%
  pivot_longer(
    cols = c("Pct_bio1", "Pct_bio1_2"),
    names_to = "Category",
    values_to = "Percent"
  ) %>%
  mutate(Buffer = factor(Buffer, levels = c("buff1km", "buff5km", "buff10km")))

# Plot percentages
ggplot(results_pct_long, aes(x = Buffer, y = Percent, fill = Category)) +
  geom_col(position = "dodge") +
  geom_text(
    aes(label = paste0(Percent, "%")),
    position = position_dodge(width = 0.9),
    vjust = -0.5,
    size = 4
  ) +
  labs(
    title = "Percentage of biodiversity projects within each buffer (PAs to 2014",
    subtitle = paste0("n = ", n_bio1, " (Definitely Biodiversity),  n = ", 
                      n_bio1_2, " (Possibly Biodiversity)"),
    x = "Buffer distance",
    y = "% of projects within buffer",
    fill = "Dataset"
  ) +
  theme_minimal(base_size = 14) +
  scale_fill_manual(
    values = c("Pct_bio1" = "#06402B", "Pct_bio1_2" = "#96D9C0"),
    labels = c("Definitely Biodiversity-Related Projects", 
               "Possibly Biodiversity-Related Projects")
  ) +
  ylim(0, 100)  # optional: ensures consistent y-axis scale

### Export for visualization in QGIS

#Standardize ID column ---
bio1 <- bio1 %>%
  rename(location_id = prjct__)

bio1_2 <- bio1_2 %>%
  rename(location_id = prjct__)

#Remove overlap: eliminate points from 'possibly' that exist in 'definitely' ---
bio1_2 <- bio1_2 %>%
  filter(!location_id %in% bio1$location_id)

#Helper function to assign buffer category to points
assign_buffer <- function(points, buffers) {
  #Default: assume all points are outside any buffer
  points$Buffer_zone <- "Outside"
  
  #Loop through buffers from smallest to largest — smallest wins
  for (buf_name in names(buffers)) {
    buf <- buffers[[buf_name]]
    
    #Find which points fall within ANY polygon in the buffer layer
    inside_logical <- lengths(st_within(points, buf)) > 0
    
    #Assign buffer name to those points (only if they don't already have a smaller one)
    points$Buffer_zone[inside_logical & points$Buffer_zone == "Outside"] <- buf_name
  }
  
  return(points)
}

#Apply to both datasets
bio1_tagged_all <- assign_buffer(bio1, buffers) %>%
  mutate(Project_type = "Bio1")

bio1_2_tagged_all <- assign_buffer(bio1_2, buffers) %>%
  mutate(Project_type = "Bio1_2")

#Export tagged items
# Combine both datasets
all_points <- bind_rows(bio1_tagged_all, bio1_2_tagged_all)

#Export to GeoPackage for QGIS
st_write(all_points, "gis/projects_tagged_buffer/to2014_tagged.gpkg",
         layer = "biodiversity_points",
         delete_layer = TRUE)
