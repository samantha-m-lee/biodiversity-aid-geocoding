# Inspecting and visualizing all geocoded country datasets from AidData, also in relation to full AidData research release
# Input: AidData research release, AidData geocoded datasets for Burundi, Colombia, DRC, Honduras, Iraq, Nepal, Nigeria, Senegal, Sierra Leone, Somalia, Timor Leste, Uganda, Malawi and Bangladesh
# Output: Visualization of year over year breakdown of geocoded data versus total projects as a stacked bar chart

library(tidyverse)

### BURUNDI

bur_geo <- read_csv("data/AidData_originals/Burundi_original/data/projects.csv")
bur_ygeo <- filter(bur_geo, is_geocoded == "1")

#plotting breakdown of projects per year
ggplot(bur_ygeo, aes(x = transactions_start_year)) +
  geom_bar() +
  labs(x = "Year", y = "Number of Projects", title = "Projects per year")

### COLOMBIA

#checking original geocoded dataset to see year range
col_geo <- read_csv("data/AidData_originals/COL_original/data/projects.csv")
col_ygeo <- filter(col_geo, is_geocoded == "1")

#plotting breakdown of projects per year
ggplot(col_geo, aes(x = transactions_start_year)) +
  geom_bar() +
  labs(x = "Year", y = "Number of Projects", title = "Projects per year")

### DRC

drc_geo <- read_csv("data/AidData_originals/DRC_original/data/projects.csv")
drc_ygeo <- filter(drc_geo, is_geocoded == "1")

#plotting breakdown of projects per year
ggplot(drc_ygeo, aes(x = transactions_start_year)) +
  geom_bar() +
  labs(x = "Year", y = "Number of Projects", title = "Projects per year")

### HONDURAS

hon_geo <- read_csv("data/AidData_originals/Honduras_original/data/projects.csv")
hon_ygeo <- filter(hon_geo, is_geocoded == "1", transactions_start_year >= 1900)

#plotting breakdown of projects per year
ggplot(hon_ygeo, aes(x = transactions_start_year)) +
  geom_bar() +
  labs(x = "Year", y = "Number of Projects", title = "Projects per year")

### IRAQ

ira_geo <- read_csv("data/AidData_originals/Iraq_original/data/projects.csv")
ira_ygeo <- filter(ira_geo, is_geocoded == "1")

#plotting breakdown of projects per year
ggplot(ira_ygeo, aes(x = transactions_start_year)) +
  geom_bar() +
  labs(x = "Year", y = "Number of Projects", title = "Projects per year")

### NEPAL

nep_geo <- read_csv("data/AidData_originals/Nepal_original/data/projects.csv")
nep_ygeo <- filter(nep_geo, is_geocoded == "1")

#plotting breakdown of projects per year
ggplot(nep_ygeo, aes(x = transactions_start_year)) +
  geom_bar() +
  labs(x = "Year", y = "Number of Projects", title = "Projects per year")

### NIGERIA

ni_geo <- read_csv("data/AidData_originals/Nigeria_original/data/projects.csv")
ni_ygeo <- filter(ni_geo, is_geocoded == "1")

#plotting breakdown of projects per year
ggplot(ni_ygeo, aes(x = transactions_start_year)) +
  geom_bar() +
  labs(x = "Year", y = "Number of Projects", title = "Projects per year")

### SENEGAL

sen_geo <- read_csv("data/AidData_originals/Senegal_original/data/projects.csv")
sen_ygeo <- filter(sen_geo, is_geocoded == "1")

#plotting breakdown of projects per year
ggplot(sen_ygeo, aes(x = transactions_start_year)) +
  geom_bar() +
  labs(x = "Year", y = "Number of Projects", title = "Projects per year")

### SIERRA LEONE

sl_geo <- read_csv("data/AidData_originals/SierraLeone_original/data/projects.csv")
sl_ygeo <- filter(sl_geo, is_geocoded == "1")

#plotting breakdown of projects per year
ggplot(sl_ygeo, aes(x = transactions_start_year)) +
  geom_bar() +
  labs(x = "Year", y = "Number of Projects", title = "Projects per year")

### SOMALIA

som_geo <- read_csv("data/AidData_originals/Somalia_original/data/projects.csv")
som_ygeo <- filter(som_geo, is_geocoded == "1")

#plotting breakdown of projects per year
ggplot(som_ygeo, aes(x = transactions_start_year)) +
  geom_bar() +
  labs(x = "Year", y = "Number of Projects", title = "Projects per year")

### TIMOR LESTE

tl_geo <- read_csv("data/AidData_originals/TimorLeste_original/data/projects.csv")
tl_ygeo <- filter(tl_geo, is_geocoded == "1")

#plotting breakdown of projects per year
ggplot(tl_ygeo, aes(x = transactions_start_year)) +
  geom_bar() +
  labs(x = "Year", y = "Number of Projects", title = "Projects per year")

### UGANDA

ug_geo <- read_csv("data/AidData_originals/Uganda_original/data/projects.csv")
ug_ygeo <- filter(ug_geo, is_geocoded == "1")

#plotting breakdown of projects per year
ggplot(ug_ygeo, aes(x = transactions_start_year)) +
  geom_bar() +
  labs(x = "Year", y = "Number of Projects", title = "Projects per year")

### MALAWI

# Note: Malawi data is in a different format - a flat xlsx with one row per
# geocoded location. All rows are geocoded; there is no is_geocoded filter.
# Date column is "Date of Agreement Signed" rather than transactions_start_year.

library(readxl)

mwi_geo <- read_excel("data/AidData_originals/Malawi_original/Malawi_release_17april2012.xlsx",
                      sheet = "Malawi Geocoded Data")

# Rename columns to match the standard structure used by other datasets
mwi_geo <- mwi_geo %>%
  rename(
    project_id             = `AMP Project ID`,
    transactions_start_year = `Date of Agreement Signed`
  )

# All rows are geocoded, so no is_geocoded filter needed
mwi_ygeo <- mwi_geo

# plotting breakdown of projects per year
ggplot(mwi_ygeo, aes(x = transactions_start_year)) +
  geom_bar() +
  labs(x = "Year", y = "Number of Projects", title = "Projects per year - Malawi")

### BANGLADESH

bgd_geo <- read_csv("data/AidData_originals/Bangladesh_original/data/projects.csv")
bgd_ygeo <- filter(bgd_geo, is_geocoded == "1")

#plotting breakdown of projects per year
ggplot(bgd_ygeo, aes(x = transactions_start_year)) +
  geom_bar() +
  labs(x = "Year", y = "Number of Projects", title = "Projects per year")

### COMBINED VERSION

keep_cols <- c("project_id", "transactions_start_year")

# For each dataset, keep only those columns that exist
bur_clean <- bur_ygeo[ , intersect(names(bur_ygeo), keep_cols)]
col_clean <- col_ygeo[ , intersect(names(col_ygeo), keep_cols)]
drc_clean <- drc_ygeo[ , intersect(names(drc_ygeo), keep_cols)]
hon_clean <- hon_ygeo[ , intersect(names(hon_ygeo), keep_cols)]
ira_clean <- ira_ygeo[ , intersect(names(ira_ygeo), keep_cols)]
nep_clean <- nep_ygeo[ , intersect(names(nep_ygeo), keep_cols)]
ni_clean  <- ni_ygeo[ , intersect(names(ni_ygeo), keep_cols)]
sen_clean <- sen_ygeo[ , intersect(names(sen_ygeo), keep_cols)]
sl_clean  <- sl_ygeo[ , intersect(names(sl_ygeo), keep_cols)]
som_clean <- som_ygeo[ , intersect(names(som_ygeo), keep_cols)]
tl_clean  <- tl_ygeo[ , intersect(names(tl_ygeo), keep_cols)]
ug_clean  <- ug_ygeo[ , intersect(names(ug_ygeo), keep_cols)]
mwi_clean <- mwi_ygeo[ , intersect(names(mwi_ygeo), keep_cols)]
bgd_clean <- bgd_ygeo[ , intersect(names(bgd_ygeo), keep_cols)]

bur_clean$source <- "bur"
col_clean$source <- "col"
drc_clean$source <- "drc"
hon_clean$source <- "hon"
ira_clean$source <- "ira"
nep_clean$source <- "nep"
ni_clean$source  <- "ni"
sen_clean$source <- "sen"
sl_clean$source  <- "sl"
som_clean$source <- "som"
tl_clean$source  <- "tl"
ug_clean$source  <- "ug"
mwi_clean$source <- "mwi"
bgd_clean$source <- "bgd"

all_geo <- rbind(bur_clean, col_clean, drc_clean, hon_clean, ira_clean, nep_clean,
                 ni_clean, sen_clean, sl_clean, som_clean, tl_clean, ug_clean,
                 mwi_clean, bgd_clean)

# Named vector for full country names (alphabetical)
country_labels <- c(
  "bgd" = "Bangladesh",
  "bur" = "Burundi",
  "col" = "Colombia",
  "drc" = "Democratic Republic of Congo",
  "hon" = "Honduras",
  "ira" = "Iraq",
  "mwi" = "Malawi",
  "nep" = "Nepal",
  "ni"  = "Nigeria",
  "sen" = "Senegal",
  "sl"  = "Sierra Leone",
  "som" = "Somalia",
  "tl"  = "Timor-Leste",
  "ug"  = "Uganda"
)

ggplot(all_geo, aes(x = transactions_start_year, fill = source)) +
  geom_bar(position = "stack") +
  scale_fill_discrete(labels = country_labels) +
  labs(x = "Year",
       y = "Number of Projects",
       fill = "Country",
       title = "Projects per Year by Dataset (Stacked)")


## Normalize based on total projects

aiddata_expanded <- read_csv("data/AidDataCore_original/AidDataCoreFull_ResearchRelease_Level1_v3.1.csv")

# Filter for only relevant countries (includes Malawi and Bangladesh)
country_iso <- c("BI", "CO", "CD", "HN", "IQ", "NP", "NG", "SN", "SL", "TL", "UG", "MW", "BD")

aiddata_filtered <- aiddata_expanded %>%
  filter(recipient_iso %in% country_iso)

# Count how many projects per year in total
total_per_year <- aiddata_filtered %>%
  group_by(year) %>%
  summarise(total_projects = n())

# Count how many projects per year subset
subset_counts <- all_geo %>%
  group_by(transactions_start_year, source) %>%
  summarise(subset_projects = n(), .groups = "drop")

subset_counts <- subset_counts %>% rename(year = transactions_start_year)

# Merge above
merged <- subset_counts %>%
  left_join(total_per_year, by = "year")

# Calculate proportion
merged <- merged %>%
  mutate(prop = subset_projects / total_projects)

# Plot normalized
ggplot(merged, aes(x = year, y = prop, fill = source)) +
  geom_bar(stat = "identity") +
  scale_fill_discrete(labels = country_labels) +
  labs(
    x = "Year",
    y = "Share of Total Projects (%)",
    fill = "Country",
    title = "Normalized Share of Projects per Year by Dataset"
  ) +
  scale_y_continuous(labels = scales::percent, limits = c(0, 0.10))

ggsave("fig_projects_per_yr1.svg", width = 10, height = 6)

### VERSION WITHOUT UGANDA (kept for reference, not run by default)

# Uncomment to run:

# aiddata_filtered_wo_ug <- filter(aiddata_filtered, recipient_iso != "UG")
# all_geo_wo_ug <- filter(all_geo, source != "ug")
#
# total_per_year_wo_ug <- aiddata_filtered_wo_ug %>%
#   group_by(year) %>%
#   summarise(total_projects = n())
#
# subset_counts_wo_ug <- all_geo_wo_ug %>%
#   group_by(transactions_start_year, source) %>%
#   summarise(subset_projects = n(), .groups = "drop")
#
# subset_counts_wo_ug <- subset_counts_wo_ug %>% rename(year = transactions_start_year)
#
# merged_wo_ug <- subset_counts_wo_ug %>%
#   left_join(total_per_year_wo_ug, by = "year")
#
# merged_wo_ug <- merged_wo_ug %>%
#   mutate(prop = subset_projects / total_projects)
#
# ggplot(merged_wo_ug, aes(x = year, y = prop, fill = source)) +
#   geom_bar(stat = "identity") +
#   scale_fill_discrete(labels = country_labels) +
#   labs(
#     x = "Year",
#     y = "Share of Total Projects",
#     fill = "Country",
#     title = "Normalized Share of Projects per Year by Dataset"
#   )