# Visualizing breakdown of precision codes
# Input: Projects with locations and biodiversity category CSVs
# Output: Absolute count and percentage stacked bar charts of precision codes by biodiversity category

library(tidyverse)
library(patchwork)

### Load full project list
projects_w_location <- read_csv("data/COL_geocoded/projects_w_locations.csv") %>%
  rename_with(tolower)

# Column names
project_id_column <- "project_id"
bio_id_column <- "project_id"
precision_column <- "precision_code"

### Load biodiversity ID lists
bio1 <- read_csv("data/COL_geocoded/cat_bio_1.csv") %>% rename_with(tolower)
bio1_2 <- read_csv("data/COL_geocoded/cat_bio_1_or_2.csv") %>% rename_with(tolower)

# Convert IDs to character and trim spaces
projects_w_location[[project_id_column]] <- trimws(as.character(projects_w_location[[project_id_column]]))
bio1[[bio_id_column]] <- trimws(as.character(bio1[[bio_id_column]]))
bio1_2[[bio_id_column]] <- trimws(as.character(bio1_2[[bio_id_column]]))

### Assign biodiversity category
projects_w_location <- projects_w_location %>%
  mutate(
    bio_category = case_when(
      .data[[project_id_column]] %in% bio1[[bio_id_column]]   ~ "Definitely Biodiversity",
      .data[[project_id_column]] %in% bio1_2[[bio_id_column]] ~ "Likely Biodiversity",
      TRUE ~ "Not Biodiversity"
    )
  )

# Convert precision_code to factor, including NA as explicit level
projects_w_location$precision_code <- factor(
  projects_w_location$precision_code,
  levels = c(1:8, NA),
  exclude = NULL
)

### Count projects per precision code and bio_category
precision_counts <- projects_w_location %>%
  group_by(precision_code, bio_category) %>%
  summarise(n = n(), .groups = "drop") %>%
  # Ensure all precision codes and categories appear, including NA
  tidyr::complete(
    precision_code = factor(c(1:8, NA), levels = c(1:8, NA), exclude = NULL),
    bio_category = c("Not Biodiversity", "Likely Biodiversity", "Definitely Biodiversity"),
    fill = list(n = 0)
  ) %>%
  mutate(
    bio_category = factor(bio_category,
                          levels = c("Definitely Biodiversity",
                                     "Likely Biodiversity",
                                     "Not Biodiversity"))
  )

# Shared x-axis labels
precision_labels <- c(
  "1"  = "1 (Exact)",
  "2"  = "2 (Near Exact)",
  "3"  = "3 (Municipality)",
  "4"  = "4 (Province)",
  "5"  = "5 (Estimated/Large Area)",
  "6"  = "6 (Country-wide)",
  "7"  = "7 (Unclear)",
  "8"  = "8 (Capital/Admin Seat)",
  "NA" = "NA (Missing)"
)

### Plot absolute counts
plot1 <- ggplot(precision_counts, aes(x = precision_code, y = n, fill = bio_category)) +
  geom_col() +
  labs(
    title = "A. Distribution of Precision Codes",
    x = "Precision Code",
    y = "Number of Projects",
    fill = "Category"
  ) +
  scale_fill_manual(
    values = c(
      "Definitely Biodiversity" = "#06402B",
      "Likely Biodiversity"     = "#96D9C0",
      "Not Biodiversity"        = "#CCCCCC"
    )
  ) +
  scale_x_discrete(labels = precision_labels) +
  theme_minimal(base_size = 14) +
  theme(axis.text.x = element_text(angle = 45, hjust = 1))

#ggsave("visualizations/fig_precision_by_cat.svg", width = 6, height = 5)

### Percentage stacked bar chart
precision_pct <- precision_counts %>%
  group_by(precision_code) %>%
  mutate(percent = n / sum(n) * 100) %>%
  ungroup()

plot2 <- ggplot(precision_pct, aes(x = precision_code, y = percent, fill = bio_category)) +
  geom_col() +
  labs(
    title = "B. Proportion of Biodiversity-Related Projects \nby Precision Code",
    x = "Precision Code",
    y = "% of Projects",
    fill = "Category"
  ) +
  scale_fill_manual(
    values = c(
      "Definitely Biodiversity" = "#06402B",
      "Likely Biodiversity"     = "#96D9C0",
      "Not Biodiversity"        = "#CCCCCC"
    )
  ) +
  scale_x_discrete(labels = precision_labels) +
  scale_y_continuous(labels = scales::percent_format(scale = 1)) +
  theme_minimal(base_size = 14) +
  theme(axis.text.x = element_text(angle = 45, hjust = 1))

#ggsave("visualizations/fig_precision_percent.svg", width = 6, height = 5)

combined <- plot1 + plot2 + plot_layout(guides = "collect")

ggsave("visualizations/fig_precision_combined.svg", combined, width = 12, height = 6)