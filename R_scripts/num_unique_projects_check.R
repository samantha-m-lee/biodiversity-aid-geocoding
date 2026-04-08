# Count unique projects in bio1 and bio2 and visualize categorization results
# Input: CSVs of cateogorized projects
# Output: Count of unique projects in bio1 and bio2, visualizes results

library(tidyverse)

# Load data
biodiversity1 <- read_csv("data/COL_geocoded/cat_bio_1.csv")
biodiversity1or2 <- read_csv("data/COL_geocoded/cat_bio_1_or_2.csv")

# Clarifying which values to get unique values for (don't want for all, e.g. names of areas)
columns_to_check <- c("project_location_ID")

# Extract unique values and pad them to the same length
unique_lists <- map(columns_to_check, ~ unique(biodiversity1[[.x]]))
max_len <- max(map_int(unique_lists, length))

# Pad with NA so all columns have equal length
unique_lists_padded <- map(unique_lists, ~ c(.x, rep(NA, max_len - length(.x))))

# Combine into a single tibble
ref_table_bio1 <- as_tibble(set_names(unique_lists_padded, columns_to_check))

unique_lists3 <- map(columns_to_check, ~ unique(biodiversity1or2[[.x]]))
max_len3 <- max(map_int(unique_lists3, length))

# Pad with NA so all columns have equal length
unique_lists_padded3 <- map(unique_lists3, ~ c(.x, rep(max_len - length(.x))))

# Combine into a single tibble
ref_table_bio2 <- as_tibble(set_names(unique_lists_padded3, columns_to_check))

# Result is 45 unique projects for bio1 and 101 for bio2

# Load full categorized project list
categorized <- read_csv("data/COL_geocoded/categorized_projects.csv")

# Clean up column name
categorized <- rename(categorized, biodiversity = "Biodiversity?")

# Count projects per category
category_counts <- categorized %>%
  mutate(category_label = case_when(
    biodiversity == 1 ~ "Definitely Biodiversity (Cat. 1)",
    biodiversity == 2 ~ "Likely Biodiversity (Cat. 2)",
    biodiversity == 3 ~ "Not Biodiversity (Cat. 3)",
    biodiversity == 4 ~ "Not Enough Information (Cat. 4)",
    TRUE ~ "Unknown"
  )) %>%
  group_by(category_label) %>%
  summarise(n = n())

# Plot
ggplot(category_counts, aes(x = category_label, y = n, fill = category_label)) +
  geom_col() +
  geom_text(aes(label = n), vjust = -0.5, size = 4) +
  labs(
    title = "Project Categorization Results",
    x = "Category",
    y = "Number of Projects"
  ) +
  scale_fill_manual(values = c(
    "Definitely Biodiversity (Cat. 1)"  = "#06402B",
    "Likely Biodiversity (Cat. 2)"      = "#96D9C0",
    "Not Biodiversity (Cat. 3)"         = "#CCCCCC",
    "Not Enough Information (Cat. 4)"   = "#E8C68A"
  )) +
  theme_minimal(base_size = 14) +
  theme(
    legend.position = "none",
    axis.text.x = element_text(angle = 45, hjust = 1)
  )

ggsave("visualizations/fig_categorization_results.svg", width = 7, height = 7)