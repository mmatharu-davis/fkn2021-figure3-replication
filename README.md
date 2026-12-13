# Replicating Figure 3 of Fell, Kaffine & Novan (2021)

Fell, Harrison, Daniel T. Kaffine, and Kevin Novan. 2021. "Emissions, Transmission, and the
Environmental Value of Renewable Energy." *American Economic Journal: Economic Policy* 13 (2): 241–72.
https://doi.org/10.1257/pol.20190258

This repository reproduces **Figure 3** of the paper: the average share of hours each month in
which the electricity grid is congested ("segmented"), for ERCOT (Texas) and MISO (Midcontinent),
January 2011 to December 2015. Everything needed is in this repository. You do not need Stata or the
original replication package.

## Contents

| File | Description |
|---|---|
| `replicate_figure3.R` | The only script. Installs packages, reads the data, makes the figure and summary tables. |
| `ERCOT_MISO_CONGEST_MONTHLY.dta` | Input data (19 KB), taken unchanged from the authors' replication package. |
| `README.md` | This file. |

## Instructions

1. **Install R** (version 4.1 or newer): https://cran.r-project.org. RStudio is optional.
2. **Download this repository.** On GitHub, click the green **Code** button, then **Download ZIP**.
   Unzip it. If you use git, you can run `git clone <repository URL>` instead.
3. **Set the working directory** to the unzipped folder. In RStudio, open `replicate_figure3.R`, then
   choose *Session → Set Working Directory → To Source File Location*. You can also run
   `setwd("path/to/folder")` in the console.
4. **Run the script.** Use `source("replicate_figure3.R")` in R, or `Rscript replicate_figure3.R`
   from a terminal opened in the folder.

The first run installs the packages `haven`, `dplyr`, `tidyr` and `ggplot2` if they are missing,
which needs an internet connection. After that, the script takes a few seconds.

## Output

The script creates an `output/` folder containing:

| File | Description |
|---|---|
| `figure3_monthly_congestion.png` | The replicated Figure 3 |
| `figure3_monthly_congestion.csv` | The monthly values plotted |
| `figure3_summary.csv` | Average congestion for 2011–2015, before 2014, and 2014 onward |

It also prints the average ERCOT congestion share, so you can compare it with the paper's figure of
about 38% of hours.

## Data

`ERCOT_MISO_CONGEST_MONTHLY.dta` comes from the authors' replication package:
Fell, Harrison, Daniel Kaffine, and Kevin Novan. *Data and Code for: Emissions, Transmission, and the
Environmental Value of Renewable Energy.* American Economic Association, 2021.
https://doi.org/10.3886/E119513V1

| Variable | Meaning |
|---|---|
| `year`, `month` | Calendar year and month |
| `d1` | First day of the month (Stata date) |
| `ERCOT` | Share of hours congested in ERCOT (monthly mean of the hourly `segmented` dummy) |
| `MISO` | Share of hours congested in MISO |
| `_merge` | Leftover Stata merge flag. Not used. |

## Software

Tested with R 4.x and the packages listed above.
