# Create visualizations for granularity, funding source and year coverage based on literature review
# Input: Literature review granularity counts, datasource counts, timeline, and year coverage CSVs
# Output: Visualizations showing granularity, funding source and year coverage based on literature review

library(ggplot2)

### GRANULARITY

gran <- read.csv("data/Lit_review/granularity_counts.csv")

# Lock in the order (CSV is already in order, make sure ggplot follows it)
gran$label <- factor(gran$label, levels = gran$label)
levels(gran$label) <- c("Global", "Regional\n(no subnational)", "Regional\n(incl. subnational)", "Single country\n(incl. subnational)")

# Plot
ggplot(gran, aes(x = label, y = n)) +
  geom_col(fill = "#06402B", width = 0.6) +
  geom_text(aes(label = n), vjust = -0.5, size = 3.5) +
  scale_y_continuous(limits = c(0, 16), expand = c(0, 0)) +
  labs(
    title = "Spatial granularity of reviewed studies",
    caption = "n = 40 studies",
    x = NULL,
    y = "Number of studies"
  ) +
  theme_minimal(base_size = 12) +
  theme(
    panel.grid.major.x = element_blank(),
    text = element_text(family = "Arial"),
    panel.grid.minor   = element_blank(),
    axis.line.x        = element_line(colour = "grey50"),
    plot.title         = element_text(face = "bold", margin = margin(b = 10))
  )

ggsave("fig_granularity.svg", width = 6, height = 4)


### FUNDING SOURCE

fund <- read.csv("data/Lit_review/funding_counts.csv")

#Lock order
fund$label <- factor(fund$label, levels = fund$label)

# Plot
ggplot(fund, aes(x = label, y = n)) +
  geom_col(fill = "#06402B", width = 0.6) +
  geom_text(aes(label = n), vjust = -0.5, size = 3.5) +
  scale_y_continuous(limits = c(0, 21), expand = c(0, 0)) +
  labs(
    title = "Funding source of reviewed studies",
    caption = "n = 40 studies",
    x = NULL,
    y = "Number of studies"
  ) +
  theme_minimal(base_size = 12) +
  theme(
    text = element_text(family = "Arial"),
    panel.grid.major.x = element_blank(),
    panel.grid.minor   = element_blank(),
    axis.line.x        = element_line(colour = "grey50"),
    plot.title         = element_text(face = "bold", margin = margin(b = 10))
  )

ggsave("fig_funding.svg", width = 6, height = 4)

### DATA SOURCE

ds <- read.csv("data/Lit_review/datasource_counts.csv")

# Order
ds$label <- factor(ds$label, levels = ds$label[order(ds$n, decreasing = TRUE)])

# Plot
ggplot(ds, aes(x = label, y = n)) +
  geom_col(fill = "#06402B", width = 0.6) +
  geom_text(aes(label = n), vjust = -0.5, size = 3.5) +
  scale_y_continuous(limits = c(0, 11), expand = c(0, 0), breaks = seq(0, 10, by = 2)) +
  labs(
    title = "Data sources used in reviewed studies",
    subtitle = "Studies may cite multiple sources",
    caption = "n = 40 studies",
    x = NULL,
    y = "Number of studies"
  ) +
  theme_minimal(base_size = 12) +
  theme(
    panel.grid.major.x = element_blank(),
    panel.grid.minor   = element_blank(),
    axis.line.x        = element_line(colour = "grey50"),
    axis.text.x        = element_text(angle = 35, hjust = 1),
    plot.title         = element_text(face = "bold", margin = margin(b = 5)),
    plot.subtitle      = element_text(colour = "grey50", size = 10)
  )

ggsave("fig_datasources.svg", width = 7, height = 4.5)


### TIMELINE

library(patchwork)

tl <- read.csv("data/Lit_review/timeline.csv")
yc <- read.csv("data/Lit_review/year_coverage.csv")

# Lock in order for Gantt (sorted by start year, earliest at top)
tl$label <- factor(tl$label, levels = rev(tl$label))

x_limits <- c(1968, 2025)
x_breaks  <- seq(1970, 2025, by = 5)

## BOTTOM: coverage histogram
p_hist <- ggplot(yc, aes(x = year, y = n_studies)) +
  geom_col(fill = "#06402B", width = 1) +
  scale_x_continuous(limits = x_limits, breaks = x_breaks, position = "top") +
  scale_y_continuous(breaks = c(0, 10, 20, 30)) +
  labs(
    caption = "n = 40 studies",
    x = NULL,
    y = "Studies\ncovering year"
  ) +
  theme_minimal(base_size = 11) +
  theme(
    panel.grid.minor    = element_blank(),
    panel.grid.major.x  = element_blank(),
    axis.text.x.top     = element_text(size = 9),
    axis.text.x         = element_blank(),
    plot.margin         = margin(b = 0)
  )

## TOP: Gantt chart
p_gantt <- ggplot(tl, aes(y = label)) +
  geom_segment(aes(x = start, xend = end, yend = label),
               linewidth = 3.5, lineend = "round", colour = "#06402B") +
  geom_point(data = subset(tl, start == end),
             aes(x = start), size = 3.5, colour = "#06402B") +
  scale_x_continuous(limits = x_limits, breaks = x_breaks) +
  labs(
    title = "Time periods covered by reviewed studies",
    x = NULL,
    y = NULL
  ) +
  theme_minimal(base_size = 11) +
  theme(
    panel.grid.major.y  = element_blank(),
    panel.grid.minor    = element_blank(),
    axis.text.y         = element_text(size = 7.5),
    axis.text.x         = element_blank(),
    plot.title          = element_text(face = "bold", margin = margin(b = 6)),
    plot.margin         = margin(t = 0)
  )

## COMBINE
p_gantt / p_hist + plot_layout(heights = c(4, 1))

ggsave("fig_timeline.svg", width = 9, height = 7)