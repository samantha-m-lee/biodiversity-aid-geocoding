# Replication Repository: Thesis - Where does the money go? Barriers to fine-grained spatial tracking of biodiversity conservation aid

**Author:** Samantha Lee  
**Program:** Master's Programme in Environmental Change and Global Sustainability, University of Helsinki  
**Year:** 2026

## Overview

This repository contains the R scripts used for the quantitative analysis in my 
master's thesis, which examines barriers to fine-grained spatial mapping of 
biodiversity conservation funding and investigates whether biodiversity aid follows 
existing protected areas in Colombia.

## Data Sources

Scripts in this repository draw on the following datasets, which are not included 
in the repository and must be downloaded separately:

- **AidData geocoded datasets** (14 country-specific datasets): available at 
  [aiddata.org](https://www.aiddata.org). Scripts use the Version 1.1 precision 
  code methodology.
- **WDPA (World Database on Protected Areas)** — Colombia polygon data: available 
  at [protectedplanet.net](https://www.protectedplanet.net)

Note: The AidData geocoded datasets and the AidData Core Research Release draw on 
different reporting sources and are not directly comparable.

## Repository Structure

All scripts are located in `R_scripts/`. They are not numbered sequentially but 
should be run in the order described below.

### 1. Data Preparation
- `data_cleaning.R` — entry point; cleans and prepares the AidData geocoded datasets
- `aiddata_exploration.R` — exploratory analysis of the AidData geocoded datasets
- `WDPA_exploration.R` — exploratory analysis of the WDPA Colombia data
- `categorization.R` — categorizes aid projects by sector/type

### 2. Buffer Analysis
- `buffer_prep.R` — prepares spatial data for buffer analysis
- `buffer_analysis.R` — main spatial buffer analysis (1, 5, 10 km buffers around protected areas)
- `buffer_analysis_to2014.R` — time-split check: buffer analysis restricted to PAs established up to 2014
- `buffer_analysis_post2014.R` — time-split check: buffer analysis restricted to PAs established after 2014
- `buffer_w_all_projects_all_yrs.R` — visualization of buffer results (all years)
- `buffer_w_all_projects_to_2014.R` — visualization of buffer results for PAs established up to 2014
- `buffer_w_all_projects_post2014.R` — visualization of buffer results for PAs established after 2014

### 3. Checks and Diagnostics
- `checking_col.R` — data quality checks on the Colombia dataset
- `num_unique_projects_check.R` — verifies unique project counts

### 4. Precision Codes and Visualizations
- `precision_codes.R` — analyzes AidData precision code distribution in Colombia
- `shp_join_precision_code.R` — joins precision code data to spatial features
- `stack_bar_cat_by_yr.R` — visualization of aid categorization by year
- `lit_review_figures.R` — produces figures summarizing the systematic literature review

## R Packages Required

tidyverse, sf, ggplot2, patchwork, dplyr, tidyr, stringdist

## Notes

Buffer distances (1, 5, 10 km) were chosen based on practical considerations and 
supervisor guidance. The post-2014 and to-2014 time-split scripts were used as 
analytical checks and are not central to the main findings.
