# Checking all aiddata core release for Colombia's date range years
# Input: AidData Research Release
# Output: Visualizations of how many projectts there are per year in both full dataset and geocoded dataset

library(tidyverse)

# Load Data, filter by Colombia

aiddata_all <- read_csv("data/AidDataCore_original/AidDataCoreDonorRecipientYear_ResearchRelease_Level1_v3.1.csv")
col_aiddata_core <- filter(aiddata_all, recipient == "Colombia")

aiddata_expanded <- read_csv("data/AidDataCore_original/AidDataCoreFull_ResearchRelease_Level1_v3.1.csv")
col_aiddata_expanded <- filter(aiddata_expanded, recipient == "Colombia")

# Plot breakdown of projects per year
ggplot(col_aiddata_core, aes(x = year)) +
geom_bar() +
labs(x = "Year", y = "Number of Projects", title = "Projects per year")

# Check original geocoded dataset to see year range
col_geo <- read_csv("data/COL_geocoded/original_files/projects.csv")
#one single project from 1994, one from each year 2003 - 2006
col_ygeo <- filter(col_geo, is_geocoded == "1")

ggplot(col_geo, aes(x = transactions_start_year)) +
  geom_bar() +
  labs(x = "Year", y = "Number of Projects", title = "Projects per year")