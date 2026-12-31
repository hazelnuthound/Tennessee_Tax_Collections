library(tidyverse)
library(scales)


tax_detail_dat <- read_csv("Output/tn_state_tax_detail.csv")

food_tax_rates <- tibble::tribble(
  ~start_date  , ~end_date    , ~rate  ,
  "2008-01-01" , "2012-06-30" , 0.055  ,
  "2012-07-01" , "2013-06-30" , 0.0525 ,
  "2013-07-01" , "2017-06-30" , 0.05   ,
  "2017-07-01" , "2022-07-31" , 0.04   ,
  "2022-08-01" , "2022-08-31" , 0.00   ,
  "2022-09-01" , "2023-07-31" , 0.04   ,
  "2023-08-01" , "2023-10-31" , 0.00   ,
  "2023-11-01" , "2026-12-31" , 0.04
) %>%
  mutate(
    across(c(start_date, end_date), as.Date)
  )

food_tax_dat <- tax_detail_dat %>%
  filter(description == "State_Food_Tax") %>%
  mutate(
    sales_date = date %m-% months(1)
  ) %>%
  left_join(
    food_tax_rates,
    by = join_by(
      sales_date >= start_date,
      sales_date <= end_date
    )
  )

# Panel boundaries, expressed in collection dates (sales month + 1)
date_range <- range(food_tax_dat$date, na.rm = TRUE)

rate_panels <- food_tax_rates %>%
  mutate(
    # the 15-day offset centers each monthly point within its panel
    xmin = start_date %m+% months(1) - days(15),
    xmax = (end_date + days(1)) %m+% months(1) - days(15),
    # trim panels to the span of the data
    xmin = pmax(xmin, date_range[1] - days(15)),
    xmax = pmin(xmax, date_range[2] + days(15)),
    rate_label = factor(
      scales::percent(rate, accuracy = 0.01),
      levels = scales::percent(
        sort(unique(rate), decreasing = TRUE),
        accuracy = 0.01
      )
    )
  ) %>%
  filter(xmin < xmax)

rate_colors <- c(
  "5.50%" = "#d73027",
  "5.25%" = "#fc8d59",
  "5.00%" = "#fee08b",
  "4.00%" = "#91cf60",
  "0.00%" = "#7b3294"
)

food_tax_graph <- food_tax_dat %>%
  ggplot(aes(x = date, y = current_fy)) +
  # panels go first so the line is drawn on top
  geom_rect(
    data = rate_panels,
    aes(xmin = xmin, xmax = xmax, ymin = -Inf, ymax = Inf, fill = rate_label),
    inherit.aes = FALSE,
    alpha = 0.3
  ) +
  geom_line(color = "blue", linewidth = 1) +
  scale_fill_manual(values = rate_colors, name = "State food tax rate") +
  scale_x_date(date_breaks = "1 year", date_labels = "%Y") +
  scale_y_continuous(
    labels = scales::label_dollar(scale = 1e-6, suffix = "M")
  ) +
  labs(
    title = "Tennessee Food Tax Collections - February 2008 to November 2026",
    x = NULL,
    y = NULL
  ) +
  theme_minimal(base_size = 13) +
  theme(
    plot.title = element_text(
      size = 18,
      face = "bold",
      # color = "black",
      hjust = 0.5
    ),
    panel.grid.minor = element_blank(),
    panel.grid.major.x = element_blank(),
    axis.text = element_text(color = "black", face = "bold"),
    axis.text.x = element_text(angle = 45, hjust = 1),
    plot.title.position = "plot",
    legend.position = "bottom",
    legend.title = element_text(face = "bold"),
    legend.text = element_text(face = "bold")
  )

food_tax_graph

ggsave(
  filename = "Output/food_tax_graph.png",
  plot = food_tax_graph,
  width = 10,
  height = 6,
  dpi = 300
)
