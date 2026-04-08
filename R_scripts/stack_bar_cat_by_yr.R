#Visualize the breakdown of the years covered by the dataset, by category
#Input: List of all projects in the Colombia dataset, list of categorized projects
#Output: Visualization of the years covered by projects in Colombia dataset

library(tidyverse)

#Load CSVs and standardize column names
all_projects <- read_csv("data/COL_geocoded/original_files/projects.csv") %>%
  rename_with(tolower)
bio1 <- read_csv("data/COL_geocoded/cat_bio_1.csv") %>% rename_with(tolower)
bio1_2 <- read_csv("data/COL_geocoded/cat_bio_1_or_2.csv") %>% rename_with(tolower)

#Column names
project_id_column <- "project_id"
bio_id_column <- "project_id"
year_column <- "transactions_start_year"

#Convert IDs to character and trim spaces
all_projects[[project_id_column]] <- trimws(as.character(all_projects[[project_id_column]]))
bio1[[bio_id_column]] <- trimws(as.character(bio1[[bio_id_column]]))
bio1_2[[bio_id_column]] <- trimws(as.character(bio1_2[[bio_id_column]]))

#Assign categories
all_projects <- all_projects %>%
  mutate(
    bio_category = case_when(
      .data[[project_id_column]] %in% bio1[[bio_id_column]]  ~ "Definitely Biodiversity",
      .data[[project_id_column]] %in% bio1_2[[bio_id_column]] ~ "Likely Biodiversity",
      TRUE ~ "Not Biodiversity"
    ),
    year = .data[[year_column]]
  )

#Count by year and category
project_counts_by_year <- all_projects %>%
  group_by(year, bio_category) %>%
  summarise(n = n(), .groups = "drop") %>%
  mutate(
    bio_category = factor(bio_category,
                      levels = c("Definitely Biodiversity",
                                 "Likely Biodiversity",
                                 "Not Biodiversity"
                      )),
    year = as.integer(year)
  )

#Summarize to check results
summary_table <- project_counts_by_year %>%
  pivot_wider(names_from = bio_category, values_from = n) %>%
  arrange(year)

#Plot absolute
ggplot(project_counts_by_year, aes(x = year, y = n, fill = bio_category)) +
  geom_col() +
  labs(
    title = "Project Counts by Year and Biodiversity Category",
    x = "Year",
    y = "Number of Projects",
    fill = "Category"
  ) +
  scale_fill_manual(values = c(
    "Not Biodiversity"        = "#CCCCCC",
    "Likely Biodiversity"   = "#96D9C0",
    "Definitely Biodiversity" = "#06402B"
  )) +
  scale_x_continuous(
    breaks = seq(1994, 2015, by = 2),
    limits = c(1993, 2015)
  )+
  theme_minimal(base_size = 14) +
  theme(axis.text.x = element_text(angle = 45, hjust = 1))

ggsave("fig_temporal_colombia.svg", width = 10, height = 7)

# Calculate percentage per year
project_pct_by_year <- project_counts_by_year %>%
  group_by(year) %>%
  mutate(percent = n / sum(n) * 100) %>%
  ungroup()

# Plot percentage stacked bar chart
ggplot(project_pct_by_year, aes(x = year, y = percent, fill = bio_category)) +
  geom_col() +
  labs(
    title = "Percentage of Locations by Biodiversity Category by Year",
    x = "Year",
    y = "% of Locations",
    fill = "Category"
  ) +
  scale_fill_manual(values = c(
    "Not Biodiversity"        = "#CCCCCC",
    "Likely Biodiversity"   = "#96D9C0",
    "Definitely Biodiversity" = "#06402B"
  )) +
  scale_y_continuous(labels = scales::percent_format(scale = 1)) +
  theme_minimal(base_size = 14)
