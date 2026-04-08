#Preparing project info for export to manually cateogorize and reimporting and formatting once categorized
#Input: List of projects from AidData
#Output: CSVs with list of 'Definitely biodiversity' and 'Likely biodiversity' projects

library(tidyverse)

### PREPARING for categorization: Getting project-only (not location specific) info

proj_ancillary <- read_csv("data/COL_geocoded/original_files/project_ancillary.csv")

#Select only relevant columns
prepsub <- subset(proj_ancillary,
                  select=c(Project_ID,PROYECTO,OBJETIVO,BENEFICIARIOS))

#Export subset of projects
write_csv(prepsub, "data/COL_geocoded/projectinfoonly.csv")

###REUNIFYING projects with categorization data included

#Open files
categorized <- read_csv("data/COL_geocoded/categorized_projects.csv")
projects_locations <- read_csv("data/COL_geocoded/projects_w_locations.csv")

#Fixing column names for join
proj_locations <- rename(projects_locations, Project_ID = project_id)

#Join tables
full_cat_list <- full_join(proj_locations, categorized, by = "Project_ID")

#Fixing column names
full_list_fixed <- rename(full_cat_list, biodiversity = "Biodiversity?")

#Filter for projects that are definitely biodiversity
biodiv_proj1 <- filter(full_list_fixed, biodiversity < 2)

#Filter for projects that could be biodiversity or are definitely biodiversity
biodiv_proj2 <- filter(full_list_fixed, biodiversity <= 2)

#Export
write_csv(biodiv_proj1, "data/COL_geocoded/cat_bio_1.csv")
write_csv(biodiv_proj2, "data/COL_geocoded/cat_bio_1_or_2.csv")