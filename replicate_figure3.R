# =============================================================================
# Replication of Figure 3 in
#   Fell, Harrison, Daniel T. Kaffine, and Kevin Novan. 2021.
#   "Emissions, Transmission, and the Environmental Value of Renewable Energy."
#   American Economic Journal: Economic Policy 13 (2): 241-72.
#   https://doi.org/10.1257/pol.20190258
#
# Figure 3: average share of hours in which the grid is congested
# ("segmented"), by month. An ERCOT hour counts as congested when the average
# pairwise price spread across its four load zones exceeds $1/MWh.
#
# HOW TO RUN
#   1. Put this script and ERCOT_MISO_CONGEST_MONTHLY.dta in the same folder,
#      or put the .dta in a "data" subfolder next to this script.
#   2. Open R or RStudio in that folder and run:   source("replicate_figure3.R")
#      or, from a terminal:                         Rscript replicate_figure3.R
#
# OUTPUT (written to an "output" folder next to this script)
#   figure3_monthly_congestion.png   the replicated figure
#   figure3_monthly_congestion.csv   the values plotted
#   figure3_summary.csv              averages before and after CREZ (2014)
#
# DATA: ERCOT_MISO_CONGEST_MONTHLY.dta, from the authors' replication package
#   (openICPSR project 119513). 60 rows, Jan 2011 - Dec 2015:
#     year, month : calendar year and month
#     d1          : first day of the month (Stata %td date)
#     ERCOT       : share of hours congested in ERCOT (mean of hourly dummy)
#     MISO        : share of hours congested in MISO
#     _merge      : leftover Stata merge flag, not used
# =============================================================================


# ---- 0. Packages -------------------------------------------------------------
# Installs anything missing the first time, then loads it.
packages <- c("haven", "dplyr", "tidyr", "ggplot2")
missing  <- packages[!vapply(packages, requireNamespace, logical(1), quietly = TRUE)]
if (length(missing) > 0) {
  install.packages(missing, repos = "https://cloud.r-project.org")
}

suppressPackageStartupMessages({
  library(haven)    # reads Stata .dta files
  library(dplyr)    # data manipulation
  library(tidyr)    # reshaping
  library(ggplot2)  # plotting
})


# ---- 1. Find the data file ---------------------------------------------------
data_name  <- "ERCOT_MISO_CONGEST_MONTHLY.dta"
candidates <- c(data_name, file.path("data", data_name))
data_file  <- candidates[file.exists(candidates)][1]

if (is.na(data_file)) {
  stop("Could not find ", data_name, ". Put it in the same folder as this ",
       "script (or in a 'data' subfolder) and set R's working directory to ",
       "that folder. Current working directory: ", getwd())
}
cat("Reading:", data_file, "\n")

dir.create("output", showWarnings = FALSE)


# ---- 2. Read and prepare the data --------------------------------------------
raw <- read_dta(data_file)

monthly <- raw %>%
  transmute(date  = as.Date(d1),         # first day of each month
            ERCOT = as.numeric(ERCOT),   # share of congested hours, ERCOT
            MISO  = as.numeric(MISO))    # share of congested hours, MISO

# Checks: 60 months, Jan 2011 - Dec 2015, shares between 0 and 1
stopifnot(
  nrow(monthly) == 60,
  min(monthly$date) == as.Date("2011-01-01"),
  max(monthly$date) == as.Date("2015-12-01"),
  all(monthly$ERCOT >= 0 & monthly$ERCOT <= 1),
  all(monthly$MISO  >= 0 & monthly$MISO  <= 1)
)

# Long format (one row per market-month) for plotting
long <- monthly %>%
  pivot_longer(c(ERCOT, MISO), names_to = "market", values_to = "share") %>%
  mutate(market = factor(market, levels = c("ERCOT", "MISO")))


# ---- 3. Make Figure 3 --------------------------------------------------------
# Styled to match the published figure: one panel, ERCOT solid, MISO dashed,
# legend in the lower left, x-axis labels every 18 months.
crez_date <- as.Date("2014-01-01")   # CREZ transmission lines essentially complete
                                     # (used for the before/after averages below)

fig3 <- ggplot(long, aes(x = date, y = share, linetype = market)) +
  geom_line(colour = "grey20", linewidth = 0.6) +
  scale_linetype_manual(values = c(ERCOT = "solid", MISO = "dashed")) +
  scale_x_date(breaks = as.Date(c("2011-01-01", "2012-07-01",
                                  "2014-01-01", "2015-07-01")),
               date_labels = "%b%y",
               expand = expansion(mult = 0.02)) +
  scale_y_continuous(limits = c(0, 0.88), breaks = seq(0, 0.8, 0.2),
                     labels = function(x) format(x, drop0trailing = TRUE),
                     expand = expansion(mult = c(0.02, 0))) +
  labs(x = "Month-Year",
       y = "Proportion of congested hours",
       linetype = NULL,
       caption = "Figure 3. Proportion of Congested Hours by Month-Year") +
  theme_classic(base_size = 12) +
  theme(panel.grid.major.y = element_line(colour = "grey80", linewidth = 0.4),
        legend.position      = c(0.02, 0.04),
        legend.justification = c(0, 0),
        legend.direction     = "horizontal",
        legend.background    = element_rect(colour = "black", linewidth = 0.4),
        legend.key.width     = unit(1.6, "cm"),
        axis.ticks.length    = unit(0.15, "cm"),
        axis.title.y         = element_text(margin = margin(r = 8)),
        axis.title.x         = element_text(margin = margin(t = 8)),
        plot.caption         = element_text(hjust = 0.5, size = 11,
                                            margin = margin(t = 12)))

print(fig3)   # shows the figure in RStudio's Plots pane

ggsave(file.path("output", "figure3_monthly_congestion.png"), fig3,
       width = 8, height = 5, dpi = 300, bg = "white")


# ---- 4. Numbers to compare with the paper ------------------------------------
summary_tab <- long %>%
  group_by(market) %>%
  summarise(mean_2011_2015        = mean(share),
            mean_2011_2013        = mean(share[date <  crez_date]),
            mean_2014_2015        = mean(share[date >= crez_date]),
            change_post_minus_pre = mean_2014_2015 - mean_2011_2013,
            min_month = format(date[which.min(share)], "%b %Y"),
            min_share = min(share),
            max_month = format(date[which.max(share)], "%b %Y"),
            max_share = max(share),
            .groups = "drop")

write.csv(long,        file.path("output", "figure3_monthly_congestion.csv"), row.names = FALSE)
write.csv(summary_tab, file.path("output", "figure3_summary.csv"),            row.names = FALSE)

cat("\n--- Share of hours congested, by market ---\n")
print(as.data.frame(summary_tab), digits = 3)
cat("\nPaper: ERCOT is congested in about 38% of hours over the sample.\n",
    "Replication (equal weight per month): ",
    sprintf("%.1f%%", 100 * summary_tab$mean_2011_2015[summary_tab$market == "ERCOT"]),
    "\n\nSaved figure and tables to the 'output' folder.\n", sep = "")
