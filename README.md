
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

The goal is to: \* place all of the data used for ecosystem summaries
and related indices \* create plotting functions for quick
visualizations of data \* create plotting functions for use in ecosystem
summaries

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

## What is available

For early development this is the data sets and associated plotting
functions.

### NLCI

``` r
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
plot(nlci) + coord_fixed(ratio = 1.5)
```

<img src="man/figures/README-unnamed-chunk-4-1.png" alt="" width="100%" />

``` r
head(nlci_sub)
#> # A tibble: 6 × 3
#>    year value variable
#>   <dbl> <dbl> <fct>   
#> 1  1950 NA    wint_nao
#> 2  1950 -1.31 air_temp
#> 3  1950 NA    sea_ice 
#> 4  1950 -0.51 icebergs
#> 5  1950 NA    sst     
#> 6  1950 NA    s27_t
plot(nlci_sub) + coord_fixed(ratio = 1.5)
```

<img src="man/figures/README-unnamed-chunk-5-1.png" alt="" width="100%" />
\### Fish community

``` r
head(fg_scaled_biomass)
#> # A tibble: 6 × 7
#>   series  gear      year fg                 value    low    high
#>   <chr>   <chr>    <dbl> <chr>              <dbl>  <dbl>   <dbl>
#> 1 2H_Fall Campelen  1997 Large Benthivore  13228. 10722.  15993.
#> 2 2H_Fall Campelen  1997 Medium Benthivore 16891.  9925.  25678.
#> 3 2H_Fall Campelen  1997 Piscivore         93433. 50940. 148601.
#> 4 2H_Fall Campelen  1997 PlankPiscivore    30725. 18388.  46176.
#> 5 2H_Fall Campelen  1997 Planktivores        652.   448.    894.
#> 6 2H_Fall Campelen  1997 Shellfish         93236. 49868. 149946.
plot_biomass(data = fg_scaled_biomass,
             series_name = "2J3K_Fall")
#> Warning: Removed 10 rows containing missing values or values outside the scale range
#> (`geom_point()`).
```

<img src="man/figures/README-unnamed-chunk-6-1.png" alt="" width="100%" />

``` r
plot_composition(data = fg_scaled_biomass,
             series_name = "2J3K_Fall")
#> Warning: Removed 7 rows containing missing values or values outside the scale range
#> (`geom_col()`).
```

<img src="man/figures/README-unnamed-chunk-7-1.png" alt="" width="100%" />

These functionals can also be applied to biomass that has not been
scaled between engel and campelen and crab scaled used on delury
depletion factors.Currently there is no 95% confidence intervals or
total biomass calculated.

``` r
head(fg_biomass)
#> # A tibble: 6 × 7
#>   series  gear      year fg                 value   low  high
#>   <chr>   <chr>    <dbl> <chr>              <dbl> <dbl> <dbl>
#> 1 2H_Fall Campelen  1997 Large Benthivore   7932.    NA    NA
#> 2 2H_Fall Campelen  1997 Medium Benthivore 10128.    NA    NA
#> 3 2H_Fall Campelen  1997 Piscivore         56024.    NA    NA
#> 4 2H_Fall Campelen  1997 PlankPiscivore    18423.    NA    NA
#> 5 2H_Fall Campelen  1997 Planktivores        391.    NA    NA
#> 6 2H_Fall Campelen  1997 Shellfish         55903.    NA    NA
plot_biomass(data = fg_biomass,
             series_name = "2J3K_Fall")
#> Warning: Removed 210 rows containing missing values or values outside the scale range
#> (`geom_ribbon()`).
#> Warning: Removed 31 rows containing missing values or values outside the scale range
#> (`geom_line()`).
#> Warning: Removed 40 rows containing missing values or values outside the scale range
#> (`geom_point()`).
```

<img src="man/figures/README-unnamed-chunk-8-1.png" alt="" width="100%" />

``` r
plot_biomass(data = fg_biomass,
             series_name = "2J3K_Fall")
#> Warning: Removed 210 rows containing missing values or values outside the scale range
#> (`geom_ribbon()`).
#> Warning: Removed 31 rows containing missing values or values outside the scale range
#> (`geom_line()`).
#> Warning: Removed 40 rows containing missing values or values outside the scale range
#> (`geom_point()`).
```

<img src="man/figures/README-unnamed-chunk-8-2.png" alt="" width="100%" />

Similarly this can be done for abundance.

``` r
head(fg_abundance)
#> # A tibble: 6 × 7
#>   series  gear      year fg                  value   low  high
#>   <chr>   <chr>    <dbl> <chr>               <dbl> <dbl> <dbl>
#> 1 2H_Fall Campelen  1997 Large Benthivore     29.7    NA    NA
#> 2 2H_Fall Campelen  1997 Medium Benthivore   103.     NA    NA
#> 3 2H_Fall Campelen  1997 Piscivore           233.     NA    NA
#> 4 2H_Fall Campelen  1997 PlankPiscivore      525.     NA    NA
#> 5 2H_Fall Campelen  1997 Planktivores         30.5    NA    NA
#> 6 2H_Fall Campelen  1997 Shellfish         12308.     NA    NA
plot_biomass(data = fg_abundance,
             series_name = "2J3K_Fall")
#> Warning: Removed 210 rows containing missing values or values outside the scale range
#> (`geom_ribbon()`).
#> Warning: Removed 31 rows containing missing values or values outside the scale range
#> (`geom_line()`).
#> Warning: Removed 40 rows containing missing values or values outside the scale range
#> (`geom_point()`).
```

<img src="man/figures/README-unnamed-chunk-9-1.png" alt="" width="100%" />

``` r
plot_biomass(data = fg_abundance,
             series_name = "2J3K_Fall")
#> Warning: Removed 210 rows containing missing values or values outside the scale range
#> (`geom_ribbon()`).
#> Warning: Removed 31 rows containing missing values or values outside the scale range
#> (`geom_line()`).
#> Warning: Removed 40 rows containing missing values or values outside the scale range
#> (`geom_point()`).
```

<img src="man/figures/README-unnamed-chunk-9-2.png" alt="" width="100%" />

The ratio of scaled biomass to abundance is also available but with no
specialized plotting function.

``` r
head(fg_biomass_abundance_ratio)
#> # A tibble: 6 × 7
#>   series  gear      year fg                 value   low  high
#>   <chr>   <chr>    <dbl> <chr>              <dbl> <dbl> <dbl>
#> 1 2H_Fall Campelen  1997 Large Benthivore  267.      NA    NA
#> 2 2H_Fall Campelen  1997 Medium Benthivore  98.2     NA    NA
#> 3 2H_Fall Campelen  1997 Piscivore         241.      NA    NA
#> 4 2H_Fall Campelen  1997 PlankPiscivore     35.1     NA    NA
#> 5 2H_Fall Campelen  1997 Planktivores       12.8     NA    NA
#> 6 2H_Fall Campelen  1997 Shellfish           4.54    NA    NA
fg_biomass_abundance_ratio |> 
  dplyr::filter(series == "2J3K_Fall",
                gear == "Campelen") |> 
  ggplot() +
  geom_line(aes(x = year, y = value, color = fg))+
  facet_wrap(fg~., scales="free")
```

<img src="man/figures/README-unnamed-chunk-10-1.png" alt="" width="100%" />
