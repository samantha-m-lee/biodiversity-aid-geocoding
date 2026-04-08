# Check how many points from bio1 and bio1_2 fall inside of each buffer (PAs for all years)
# Input: Project lists as points in EPSG:3116, buffers in EPSG:3116
# Output: Visualizations of projects in/out of buffers as absolute values and percentages

library(sf)
library(dplyr)
library(tidyverse)

# Load shapefiles
bio1 <- st_read("gis/projects_3116projection/bio1_3116.shp")
bio1_2 <- st_read("gis/projects_3116projection/bio1_2_3116.shp")

# Prep for stats calculations
n_bio1 <- nrow(bio1)
n_bio1_2 <- nrow(bio1_2)

### ALL PAs (independent of year)

# List buffers with readable labels
buffers <- list(
  "1 km"  = st_read("gis/buffers/pas_buff_1000m.shp"),
  "5 km"  = st_read("gis/buffers/pas_buff_5km.shp"),
  "10 km" = st_read("gis/buffers/pas_buff_10km.shp")
)

# Count how many project locations are within each buffer
results <- lapply(names(buffers), function(name) {
  buf <- buffers[[name]]
  
  bio1_join <- st_join(bio1, buf, join = st_within, left = FALSE) %>%
    distinct(geometry, .keep_all = TRUE)
  
  bio1_2_join <- st_join(bio1_2, buf, join = st_within, left = FALSE) %>%
    distinct(geometry, .keep_all = TRUE)
  
  count_bio1   <- nrow(bio1_join)
  count_bio1_2 <- nrow(bio1_2_join)
  
  data.frame(
    Buffer = name,
    Definitely_Biodiversity = count_bio1,
    Likely_Biodiversity     = count_bio1_2,
    Pct_bio1   = round(100 * count_bio1   / n_bio1,   1),
    Pct_bio1_2 = round(100 * count_bio1_2 / n_bio1_2, 1)
  )
}) %>%
  bind_rows() %>%
  mutate(Buffer = factor(Buffer, levels = c("1 km", "5 km", "10 km")))

# Add n as attributes
attr(results, "n_bio1")   <- n_bio1
attr(results, "n_bio1_2") <- n_bio1_2

### Absolute count plot
results_long <- results %>%
  pivot_longer(
    cols = c("Definitely_Biodiversity", "Likely_Biodiversity"),
    names_to = "Category",
    values_to = "Count"
  )

ggplot(results_long, aes(x = Buffer, y = Count, fill = Category)) +
  geom_col(position = "dodge") +
  labs(
    title = "Number of biodiversity-related project locations within each buffer",
    subtitle = paste0("n = ", n_bio1, " (Definitely Biodiversity), n = ",
                      n_bio1_2, " (Likely Biodiversity)"),
    x = "Buffer distance",
    y = "Number of project locations",
    fill = "Category"
  ) +
  scale_fill_manual(
    values = c(
      "Definitely_Biodiversity" = "#06402B",
      "Likely_Biodiversity"     = "#96D9C0"
    ),
    labels = c(
      "Definitely_Biodiversity" = "Definitely Biodiversity-Related",
      "Likely_Biodiversity"     = "Likely Biodiversity-Related"
    )
  ) +
  theme_minimal(base_size = 14)

### Percentage plot
results_pct_long <- results %>%
  select(Buffer, Pct_bio1, Pct_bio1_2) %>%
  pivot_longer(
    cols = c("Pct_bio1", "Pct_bio1_2"),
    names_to = "Category",
    values_to = "Percent"
  )

ggplot(results_pct_long, aes(x = Buffer, y = Percent, fill = Category)) +
  geom_col(position = "dodge") +
  geom_text(
    aes(label = paste0(Percent, "%")),
    position = position_dodge(width = 0.9),
    vjust = -0.5,
    size = 4
  ) +
  labs(
    title = "Proportion of biodiversity-related project locations within \nPA buffer zones",
    subtitle = paste0("n = ", n_bio1, " (Definitely Biodiversity), n = ",
                      n_bio1_2, " (Likely Biodiversity)"),
    x = "Buffer distance",
    y = "% of project locations within buffer",
    fill = "Category"
  ) +
  scale_fill_manual(
    values = c(
      "Pct_bio1"   = "#06402B",
      "Pct_bio1_2" = "#96D9C0"
    ),
    labels = c(
      "Pct_bio1"   = "Definitely Biodiversity-Related",
      "Pct_bio1_2" = "Likely Biodiversity-Related"
    )
  ) +
  ylim(0, 100) +
  theme_minimal(base_size = 14)

ggsave("visualizations/per_proj_buffer.svg", width = 8, height = 6)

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
st_write(all_points, "gis/projects_tagged_buffer/allyrs_tagged.gpkg",
         layer = "biodiversity_points",
         delete_layer = TRUE)
