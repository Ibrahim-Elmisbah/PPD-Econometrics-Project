library(sf)
library(dplyr)
library(ggplot2)
library(haven)

Main <- function() {
  city_borders <- st_read("drive/fiscal_capacity/source/raw/data_raw/cities_borders.shp")
  
  cities_master <- read_dta("drive/fiscal_capacity/output/derived_large/data_main/cities.dta")
  
  year_list <- seq(1600, 1725, 25)
  
  terr_list <- c("B3742")
  
  lapply(terr_list, function(t) lapply(year_list, function(y) 
    BuildPlot(type = "one_terr", city_borders = city_borders, cities_master = cities_master,
              terr_plt = t, year_plt = y)))  
  
  terr_list <- ""
  year_list <- seq(1400, 1700, 100)
  year_list <- c(year_list, 1789)
  
  lapply(terr_list, function(t) lapply(year_list, function(y) 
    BuildPlot(type = "all_terrs", city_borders = city_borders, cities_master = cities_master,
              terr_plt = t, year_plt = y)))
}


BuildPlot <- function(type, terr_plt, year_plt, city_borders, cities_master) {

  cities_plt <- cities_master %>%
    filter(year == year_plt) %>%
    select(-c(latitude, longitude))
 
  if (type == "one_terr") {
    cities_plt <- cities_plt %>%
      filter(terr_id == terr_plt)
  } 

  terr_map <- full_join(city_borders, cities_plt)

  terr_cent <- unique(na.omit(terr_map$year_centr))

  OutputPlot(type, terr_map, terr_plt, year_plt, terr_cent)
}


OutputPlot <- function(type, terr_map, terr_plt, year_plt, terr_cent, all_terr = "all") {

  if (all_terr == "terr") {
    terr_map <- filter(terr_map, terr_id == terr_plt)
  }

  if (type == "centr") {
    plt <- ggplot(terr_map) + 
      geom_sf(aes(fill=as.factor(centr), color=as.factor(centr)))
  } else {
    plt <- ggplot(terr_map) + 
      geom_sf(aes(fill=terr_id, color=terr_id))
  }

  plt <- plt +
    annotate("text", -Inf, Inf, label = year_plt, size = 11, hjust = -0.1, vjust = 1.1)
  
  plt <- plt +
    theme_bw() +
    theme(legend.position = "none",
          panel.grid.major = element_blank(),
          axis.title.x=element_blank(),
          axis.title.y=element_blank(),
          panel.grid.minor = element_blank(),
          plot.title = element_text(hjust = 0.5))

  if (type == "centr") {
    plt <- plt + scale_fill_manual(values = c("grey", "black")) + scale_color_manual(values = c("grey", "black"))
  } else {
    plt <- plt + scale_fill_grey(start = 0, end = .9, na.value = "grey") + 
      scale_color_grey(start = 0, end = .9, na.value = "grey")
  }

  ggsave(sprintf("output/analysis/TerritoriesMaps/%s_%s_%s.png", all_terr, terr_plt, year_plt),
         device = "png")
}

Main()
