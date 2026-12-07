ApplyTheme <- function(plt) {
  plt <- plt +
    theme_bw() +
    theme(
      panel.grid.major = element_line(color = "grey80"),
      panel.grid.minor = element_blank(),
      legend.position = "bottom",
      legend.justification = "top",
      legend.box = "horizontal",
      legend.margin = margin(4, 4, 4, 4),
      legend.background = element_rect(fill = "white", color = "black", linewidth = 0.5),
      legend.text = element_text(size = 12, colour = "black"),
      axis.title.y = element_text(size = rel(1.2)),
      axis.title.x = element_text(size = rel(1.2)),
      axis.text = element_text(size = rel(1.1)),
      plot.margin = margin(10, 10, 10, 10),
      plot.title = element_text(size = 16, hjust = 0.5)
    ) +
    guides(fill = FALSE, color = guide_legend(title = NULL, override.aes = list(fill = NA)))
  
  return(plt)
}
