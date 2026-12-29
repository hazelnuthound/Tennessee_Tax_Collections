library(tidyverse)
library(readxl)

d <- read_csv("Output/tn_state_tax_detail_dat.csv") %>%
  filter(description == "State_Food_Tax") %>%
  ggplot(aes(x = date, y = current_fy)) +
  geom_line(color = "#21618C", linewidth = 1.1) +
  scale_x_date(date_breaks = "1 year", date_labels = "%Y") +
  scale_y_continuous(
    labels = scales::label_dollar(scale = 1e-6, suffix = "M")
  ) +
  labs(
    title = "Tennessee Food Tax Collections",
    x = NULL,
    y = NULL
  ) +
  theme_minimal(base_size = 13) +
  theme(
    plot.title = element_text(
      size = 18,
      face = "bold",
      color = "#17365D",
      hjust = 0.5
    ),
    panel.grid.minor = element_blank(),
    panel.grid.major.x = element_blank(),
    axis.text = element_text(color = "#555555"),
    plot.title.position = "plot"
  )