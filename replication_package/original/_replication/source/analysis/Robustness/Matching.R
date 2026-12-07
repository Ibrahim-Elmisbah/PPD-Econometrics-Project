rm(list = ls())
library(haven)
library(dplyr)
library(fixest)
library(MatchIt)

Main <- function() {
  AddLabels()

  territories_1500 <- read_dta("output/analysis/TerritoriesPrediction/terr_probit.dta")
  
  territories <- read_dta("drive/fiscal_capacity/output/derived_large/data_main/territories.dta") %>% 
    left_join(territories_1500 %>% 
                select(terr_id, ends_with("_1500")), by = c("terr_id"))
  
  cities <- read_dta("drive/fiscal_capacity/output/derived_large/data_main/cities.dta") %>%
   left_join(territories_1500 %>%
               select(terr_id, ends_with("_1500")), by = "terr_id")
  
  marriages <- read_dta("drive/fiscal_capacity/output/derived_large/data_main/marriages.dta") %>%
    left_join(territories_1500 %>%
                select(terr_id, ends_with("_1500")), by = "terr_id")
  
  PropensityParam(territories_1500, territories, cities, marriages,
                  propensity_col = "ever_centr_pred_1500", method = "nearest")
  PropensityParam(territories_1500, territories, cities, marriages,
                  propensity_col = "ever_centr_pred_1500", method = "full")
  PropensityParam(territories_1500, territories, cities, marriages,
                  propensity_col = "cities_dir_ln_1500", method = "nearest")
  PropensityParam(territories_1500, territories, cities, marriages,
                  propensity_col = "cities_dir_ln_1500", method = "full")
  PropensityParam(territories_1500, territories, cities, marriages,
                  propensity_col = "frac_contr_1500", method = "nearest")
  PropensityParam(territories_1500, territories, cities, marriages,
                  propensity_col = "frac_contr_1500", method = "full")
  
  PropensityRightTail(territories_1500, territories, cities, marriages,
                      propensity_col = "ever_centr_pred_1500")
  PropensityRightTail(territories_1500, territories, cities, marriages,
                      propensity_col = "cities_dir_ln_1500")
  PropensityRightTail(territories_1500, territories, cities, marriages,
                      propensity_col = "frac_contr_1500")
}


PropensityParam <- function(territories_1500, territories, cities, marriages,
                            propensity_col = "ever_centr_pred_1500", method = "nearest") {

  lhs <- paste(c("ever_centr"), collapse = ', ')
  rhs <- paste(c(propensity_col), collapse = ' + ')
  formula <- as.formula(sprintf("%s ~ %s", lhs, rhs))
  match <- matchit(formula,
                   method = method, data = territories_1500,
                   link = "probit")
  
  data_match <- match.data(match)
  
  mean(data_match$weights)
  mean(data_match$distance)
  
  saveRDS(data_match, sprintf("output/analysis/Robustness/matching/propensity_%s_%s.RDS", method, propensity_col))

  territories_rel <- territories %>% 
    inner_join(data_match %>% 
                 select(terr_id, distance, weights), by = "terr_id")
  
  cities_rel <- cities %>% 
    inner_join(data_match %>% 
                 select(terr_id, distance, weights), by = "terr_id")
  
  marriages_rel <- marriages %>% 
    inner_join(data_match %>% 
                 select(terr_id, distance, weights), by = "terr_id")
  
  RegressionResultsOut(territories_rel, cities_rel, propensity_col = propensity_col, method = method,
                    weights=TRUE)
  return(NULL)
}


PropensityRightTail <- function(territories_1500, territories, cities, marriages,
                                propensity_col = "ever_centr_pred_1500", n_quant = 10) {
  territories_1500 <- territories_1500 %>% 
    mutate(score_centr = ntile(!!sym(propensity_col), n_quant))
  
  method <- "right_tail"
  
  saveRDS(territories_1500, sprintf("output/analysis/Robustness/matching/propensity_%s_%s.RDS", method, propensity_col))

  territories_rel <- territories %>% 
    left_join(territories_1500 %>% 
                select(terr_id, score_centr), by = "terr_id") %>% 
    filter(score_centr == n_quant)
    

  test <- territories_rel %>% 
    filter(fvanish_noext == 100)

  cities_rel <- cities %>% 
    left_join(territories_1500 %>% 
                select(terr_id, score_centr), by = "terr_id") %>% 
    filter(score_centr == n_quant)
  
  marriages_rel <- marriages %>% 
    left_join(territories_1500 %>% 
                select(terr_id, score_centr), by = "terr_id") %>% 
    filter(score_centr == n_quant)

  
  RegressionResultsOut(territories_rel, cities_rel, propensity_col = propensity_col, method = method,
                    weights=FALSE)
  return(NULL)
}


RegressionResultsOut <- function(territories, cities, propensity_col, method, weights=FALSE) {
  rhs_vars <- c("centr", "centrXdecade")
  rhs_labels <- c("Treated", "Treated $\\times$ Decades Since")
  cluster_var <- "TERR_ID"
  
  if (!weights) {
    territories <- territories %>% 
      mutate(weights = 1)
    cities <- cities %>% 
      mutate(weights = 1)
  }
  
  number_territories <- length(unique(territories$terr_id))
  number_cities <- length(unique(cities$city_id))
  
  unit_list <- c(rep(number_territories, 3), number_cities)

  est_1 <- feols(GetFormula(lhs_vars = "fvanish_noext", rhs_vars = rhs_vars,
                            fe_vars = c("TERR_ID", "year")), 
                 territories, weights = territories$weights, cluster = cluster_var)
  est_2 <- feols(GetFormula(lhs_vars = "cities_dir_ln", rhs_vars = rhs_vars,
                            fe_vars = c("TERR_ID", "year")), 
                 territories, weights = territories$weights, cluster = cluster_var)
  est_3 <- feols(GetFormula(lhs_vars = "nbr_length_own_sh", rhs_vars = rhs_vars,
                            fe_vars = c("TERR_ID", "year")), 
                 territories, weights = territories$weights, cluster = cluster_var)
  est_4 <- feols(GetFormula(lhs_vars = "nbr_length_own_sh", rhs_vars = rhs_vars,
                            fe_vars = c("city_id", "TERR_ID", "year")),
                 cities, weights = cities$weights, cluster = cluster_var)
  
  out_file <- sprintf("output/analysis/Robustness/matching/propensity_%s_%s_out.tex", method, propensity_col)
  etable(est_1, est_2 , est_3, est_4, keep = rhs_labels, 
         style.tex = style.tex("aer", stats.title = "\\midrule", fixef.title = ""), 
         extralines = list("__Number of Units" = unit_list),
         fitstat = ~ r2 + n, file = out_file, replace = T)
}


AddLabels <- function() {
  setFixest_dict(c(
    year = "Year",
    city_id = "City",
    id_place = "Place",
    terr_id = "Territory",
    TERR_ID = "Territory",
    CIRCLE = "Imperial Circle",
    nbr_length_own_sh = "Compactness",
    fvanish_noext = "Vanishing",
    cities_dir_ln =  "Size",
    stype_pldg = "Pawn",
    cities_lo3_gain_ln = "Connectedness (Cities)",
    rulers_lo3_gain_ln = "Connectedness (Rulers)",
    constr_mil = "Military",
    centr = "Treated",
    centrXdecade = "Treated $\\times$ Decades Since")
  )
}


GetFormula <- function(lhs_vars, rhs_vars, fe_vars = NULL, trend_var = NULL, add_vars = NULL) {
  lhs <- lhs_vars  # paste(lhs_vars, collapse = ', ')
  rhs <- paste(rhs_vars, collapse = ' + ')
  
  if (is.null(fe_vars)) {
    fe_comp <- ""
  } else {
    fe <- paste(fe_vars, collapse = ' + ')
    fe_comp <- sprintf("| %s", fe)
  }
  
  if (is.null(trend_var)) {
    trend_comp <- ""
  } else {
    trend_comp <- sprintf("+ i(%s, %s)", trend_var, fe_vars[length(fe_vars)])
  }
  
  if (is.null(add_vars)) {
    add_comp <- ""
  } else {
    add_comp <- sprintf("+ %s", add_vars)
  }
  
  formula_string <- sprintf("%s ~ %s %s %s %s", lhs, rhs, trend_comp, add_comp, fe_comp)
  
  formula <- as.formula(formula_string)
  
  return(formula)
}

Main()
