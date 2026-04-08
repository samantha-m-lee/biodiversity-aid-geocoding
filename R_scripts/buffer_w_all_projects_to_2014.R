# Compare biodiversity projects (bio1, bio1_2) against all aid projects within each buffer zone (PAs before 2014)
# Input: Project lists as points in EPSG:3116, buffers for before 2014 in EPSG:3116
# Output: Visualizations of biodiversity vs. all projects inside buffers for PAs created before 2014
#         as absolute counts and as percentage of biodiversity projects among all projects within each buffer

library(sf)
library(dplyr)
library(tidyverse)

### Load biodiversity datasets
bio1 <- st_read("gis/projects_3116projection/bio1_3116.shp")
bio1_2 <- st_read("gis/projects_3116projection/bio1_2_3116.shp")

n_bio1 <- nrow(bio1)
n_bio1_2 <- nrow(bio1_2)

### Load ALL projects dataset
all_projects <- st_read("gis/projects_3116projection/all_proj_3116.shp")
n_all <- nrow(all_projects)

### Load buffers
buffers <- list(
  buff1km = st_read("gis/buffers/pasto2014_buff_1000m.shp"),
  buff5km = st_read("gis/buffers/pasto2014_buff_5km.shp"),
  buff10km = st_read("gis/buffers/pasto2014_buff_10km.shp")
)

# Number of all projects
n_all <- nrow(all_projects)

# Function to count points inside each buffer for any dataset
count_in_buffer <- function(points, buffer) {
  joined <- st_join(points, buffer, join = st_within, left = FALSE) %>%
    distinct(geometry, .keep_all = TRUE)
  nrow(joined)
}

#Compute counts for ALL projects + biodiversity subsets
buffer_summary <- lapply(names(buffers), function(name) {
  buf <- buffers[[name]]
  
  #Count points
  count_all   <- count_in_buffer(all_projects, buf)
  count_bio1  <- count_in_buffer(bio1, buf)
  count_bio1_2 <- count_in_buffer(bio1_2, buf)
  
  #Percentages INSIDE each buffer (bio points / all points inside buffer)
  pct_bio1_of_all  <- ifelse(count_all > 0, round(100 * count_bio1 / count_all, 1), 0)
  pct_bio1_2_of_all <- ifelse(count_all > 0, round(100 * count_bio1_2 / count_all, 1), 0)
  
  data.frame(
    Buffer = name,
    All_Projects = count_all,
    Bio1_Projects = count_bio1,
    Bio1_2_Projects = count_bio1_2,
    Pct_Bio1_of_All = pct_bio1_of_all,
    Pct_Bio1_2_of_All = pct_bio1_2_of_all
  )
}) %>%
  bind_rows()

#Pivot for visualization
buffer_counts_long <- buffer_summary %>%
  pivot_longer(
    cols = c("Bio1_Projects", "Bio1_2_Projects", "All_Projects"),
    names_to = "Category",
    values_to = "Count"
  ) %>%
  mutate(
    Buffer = factor(Buffer, levels = c("buff1km","buff5km","buff10km")),
    Category = factor(
      Category,
      levels = c("Bio1_Projects", "Bio1_2_Projects", "All_Projects"),
      labels = c("Definitely Biodiversity",
                 "Possibly Biodiversity",
                 "All Projects")
    )
  )

#Plot abs
ggplot(buffer_counts_long, aes(x = Buffer, y = Count, fill = Category)) +
  geom_col(position = "dodge") +
  labs(
    title = "Project locations inside PA buffers (PAs to 2014)",
    subtitle = paste0("Total locations = ", n_all),
    x = "Buffer distance",
    y = "Number of locations",
    fill = "Category"
  ) +
  theme_minimal(base_size = 14) +
  scale_fill_manual(
    values = c(
      "Definitely Biodiversity" = "#06402B",
      "Possibly Biodiversity"   = "#96D9C0",
      "All Projects"            = "#58A27C"
    )
  )

#Pivot again for pct

buffer_pct_long <- buffer_summary %>%
  mutate(
    Definitely = Pct_Bio1_of_All,
    Possibly   = Pct_Bio1_2_of_All
  ) %>%
  select(Buffer, Definitely, Possibly) %>%
  pivot_longer(
    cols = c(Definitely, Possibly),
    names_to = "Category",
    values_to = "Percent"
  ) %>%
  mutate(
    Category = recode(Category,
                      "Definitely" = "Definitely Biodiversity",
                      "Possibly"   = "Possibly Biodiversity"),
    Buffer = factor(Buffer, levels = c("buff1km","buff5km","buff10km"))
  )

#Plot percent
ggplot(buffer_pct_long, aes(x = Buffer, y = Percent, fill = Category)) +
  geom_col(position = "dodge") +
  geom_text(
    aes(label = paste0(Percent, "%")),
    position = position_dodge(width = 0.9),
    vjust = -0.4, size = 4
  ) +
  labs(
    title = "Percentage of biodiversity projects among all projects inside buffers (PAs to 2014)",
    x = "Buffer",
    y = "% of projects",
    fill = "Category"
  ) +
  theme_minimal(base_size = 14) +
  scale_fill_manual(
    values = c(
      "Definitely Biodiversity" = "#06402B",
      "Possibly Biodiversity"   = "#96D9C0"
    )
  ) +
  ylim(0, 100)
