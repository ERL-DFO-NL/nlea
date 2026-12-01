
<!-- README.md is generated from README.Rmd. Please edit that file -->

# nlea: Curated Ecosystem Data for the Newfoundland and Labrador Region

<img src="man/figures/nlea_batch1.jpg" align="right" height="120"/>

#### This is an experimental R package currently in development!

`nlea` provides curated data sets to support an Ecosystem Approach to
Fisheries Management (EAFM) in Canada’s Newfoundland and Labrador
Region. It contains data sets used for ecosystem summaries and related
of oceanographic, environmental, and biological data crucial for
research stock assessment.

### Goal

The goal is to: 
- place all of the data used for ecosystem summaries and
related indices 
- create plotting functions for quick visualizations of
data 
- create plotting functions for use in ecosystem summaries

## Installation

You can install the development version of `nlea` from GitHub:

``` r
# install.packages("remotes")
remotes::install_github("ERL-DFO-NL/nlea")
```

## Quick Start

This is currently under development but here is what we have so far.

``` r
library(nlea)
library(ggplot2) #for customization
#> Warning: package 'ggplot2' was built under R version 4.6.2

# 1. Load data (e.g. Newfoundland Climate Index)
data("nlci")

# 2. Look at data
head(nlci)
#> # A tibble: 6 × 3
#>    year variable value
#>   <dbl> <chr>    <dbl>
#> 1  1950 nlci     NA   
#> 2  1951 nlci      0.22
#> 3  1952 nlci      0.1 
#> 4  1953 nlci      0.16
#> 5  1954 nlci     -0.3 
#> 6  1955 nlci      0.23

# 3. Quick plot
plot(nlci)
```

<img src="man/figures/README-unnamed-chunk-3-1.png" alt="" width="100%" />

## Available Data (development)

> List of where we are going

| Dataset | Description | Source |
|----|----|----|
| nlci | Aggregated NL Climate Index (NLCI) | [Cyr and Galbrath et al 2021](https://doi.org/10.20383/103.01670) |
| nlci_sub | Natural sign NLCI subindices | [Cyr and Galbrath et al 2021](https://doi.org/10.20383/103.01670) |
| fg_abundance | Abundance from RV survey of functional groups | EcoSum Resdoc |
| fg_biomass | Biomass from RV survey of functional groups | EcoSum Resdoc |
| fg_biomass_abundance_ratio | Biomass-Abundance ratio from RV survey of functional groups | EcoSum Resdoc |
| fg_scaled_biomass | Scaled biomass from RV survey of functional groups | EcoSum Resdoc |
| TBA | Zooplankton indices | AZMP regional tech report |
| TBA | Species biomass | EcoSum Resdoc |
| TBA | Biomass density by EPU | EcoSum Resdoc |
| TBA | Diets of key predators | EcoSum Resdoc |
| TBA | Stomach weights | EcoSum Resdoc |
| TBA | TCI vs catch ratio | NAFO SAR |
| TBA | landings by functional guilds | NAFO SAR |
| TBA | Fishing Effort | Open data/Res doc |

> This is the issue of spatial data and how we will deal with that

- Fishing effort layers
- Bottom temperature (CABOTS)
