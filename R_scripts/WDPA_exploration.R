#Exploration of PA data
#Input: CSV of all PAs in Colombia from WDPA
#Output: Visualizations exploring PA data

library(tidyverse)

pas_colombia <- read_csv("data/WDPA/WDPA_COL_all.csv")

### Creating a reference table to know what are the possible values of categeorizing columns

#Clarifying which values to get unique values for (don't want for all, e.g. names of areas)
columns_to_check <- c("DESIG", "DESIG_TYPE", "STATUS", "STATUS_YR", "GOV_TYPE", "OWN_TYPE")

#Extract unique values and pad them to the same length
unique_lists <- map(columns_to_check, ~ unique(pas_colombia[[.x]]))
max_len <- max(map_int(unique_lists, length))

#Pad with NA so all columns have equal length
unique_lists_padded <- map(unique_lists, ~ c(.x, rep(NA, max_len - length(.x))))

#Combine into a single tibble
ref_table <- as_tibble(set_names(unique_lists_padded, columns_to_check))

### Visualizing how many designations there are for each year

#Get count of for each year
yr_counts <- setNames(data.frame(table(pas_colombia$STATUS_YR)),c("Year","Count"))

#Fix the formatting of the year column since it wasn't a number before and get rid of the 0
yr_counts$Year <- as.numeric(as.character(yr_counts$Year))
yr_counts <- yr_counts |> 
  filter(Year > 0)

#Plot how many designations there are for each year
ggplot(data=yr_counts, aes(x=Year, y=Count, group=1)) +
  geom_line()+
  geom_point()+
  scale_x_continuous(
    breaks = seq(1935, 2025, by = 5),
    limits = c(1935, 2025)
  )

### Visualizing designation by area

#Convert scientific notation to "regular" and round to two decimal places
pas_colombia$GIS_AREA <- round(pas_colombia$GIS_AREA * 10, 2)

#Trying different filters to check how many outliers this returns
pas_colombia_min1km <- pas_colombia |> 
  filter(GIS_AREA > 1)

pas_colombia_min10km <- pas_colombia |> 
  filter(GIS_AREA > 10)

rn_soc_civil <- pas_colombia |> 
  filter(DESIG == "Reserva Natural de la Sociedad Civil")

pas_colombia_no_sc <- pas_colombia |> 
  filter(DESIG != "Reserva Natural de la Sociedad Civil")

pas_colombia_no_sc_no_marine <- pas_colombia_no_sc |> 
  filter(MARINE != 2)

#Plotting filtered data to check on outliers
ggplot(data=pas_colombia, aes(x= 1,y=GIS_AREA))+
  geom_boxplot(outlier.shape = NA)+
  scale_y_continuous(limits = quantile(pas_colombia$GIS_AREA, c(0.05, 0.6)))

ggplot(data=pas_colombia_min10km, aes(x= 1, y=GIS_AREA))+
  geom_boxplot(outlier.shape = NA)+
  scale_y_continuous(limits = quantile(pas_colombia_min10km$GIS_AREA, c(0.05, 0.6)))

ggplot(data=pas_colombia_no_sc, aes(x= 1,y=GIS_AREA))+
  geom_boxplot(outlier.shape = NA)+
  scale_y_continuous(limits = quantile(pas_colombia_no_sc$GIS_AREA, c(0.05, 0.6)))

ggplot(pas_colombia_no_sc_no_marine, aes(x=GIS_AREA)) + 
  geom_density()