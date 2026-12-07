rm(list = ls())
library(haven)
library(dplyr)
library(fixest)
library(xtable)
library(conleyreg)


Main <- function() {
  territories <- read_dta("drive/fiscal_capacity/output/derived_large/data_main/territories.dta")
  cities <- read_dta("drive/fiscal_capacity/output/derived_large/data_main/cities.dta")
  marriages <- read_dta("drive/fiscal_capacity/output/derived_large/data_main/marriages.dta")

  StandardErrors(territories, cities, marriages)
}


StandardErrors <- function(territories, cities, marriages) {
  rhs_vars <- c("centr", "centrXdecade")
  
  fe_vars <- c("terr_id", "year")

  ses_1 <- OverallSEs(lhs_label = "Vanishing",
                      GetFormula(lhs_vars = "fvanish_noext", rhs_vars = rhs_vars,
                                 fe_vars = fe_vars),
                      territories)

  ses_2 <- OverallSEs(lhs_label = "Size",
                      GetFormula(lhs_vars = "cities_dir_ln", rhs_vars = rhs_vars,
                                 fe_vars = fe_vars),
                      territories)
  
  ses_3 <- OverallSEs(lhs_label = "Compactness (Terr.)",
                      GetFormula(lhs_vars = "nbr_length_own_sh", rhs_vars = rhs_vars,
                                 fe_vars = fe_vars),
                      territories)
  
  fe_vars <- c("TERR_ID", "city_id", "year")
  ses_4 <- OverallSEs(lhs_label = "Compactness (Cities)",
                      GetFormula(lhs_vars = "nbr_length_own_sh", rhs_vars = rhs_vars,
                                 fe_vars = fe_vars),
                      cities)
    
  ses_5 <- OverallSEs(lhs_label = "Pawns",
                      GetFormula(lhs_vars = "stype_pldg", rhs_vars = rhs_vars,
                                 fe_vars = fe_vars),
                      cities)
  
  fe_vars <- c("terr_id", "year")
  
  ses_6 <- OverallSEs(lhs_label = "Marriages (Rulers)",
                      GetFormula(lhs_vars = "rulers_lo3_gain_ln", rhs_vars = rhs_vars,
                                 fe_vars = fe_vars),
                      marriages)

  ses_7 <- OverallSEs(lhs_label = "Marriages (Cities)",
                      GetFormula(lhs_vars = "cities_lo3_gain_ln", rhs_vars = rhs_vars,
                                 fe_vars = fe_vars),
                      marriages)
    
  fe_vars <- c("TERR_ID", "city_id", "year")

  ses_8 <- OverallSEs(lhs_label = "Military",
                      GetFormula(lhs_vars = "constr_mil", rhs_vars = rhs_vars,
                                 fe_vars = fe_vars),
                      cities)
  
  first_row <- c("", "Territory", "Imperial Circle", "Conley (100km)", "Conley (200km)", "Conley (400km)")
  second_row <- c("\\toprule", "", "", "", "", "")
  
  ses <- rbind(first_row, second_row,
               ses_1, ses_2, ses_3, ses_4, ses_5, ses_6, ses_7, ses_8)

  print(xtable(ses), include.rownames=FALSE, include.colnames = FALSE,
        math.style.exponents = TRUE, sanitize.text.function=function(x){x},
        file = "output/analysis/Robustness/ses.tex")

} 


OverallSEs <- function(lhs_label, formula, data) {
  rhs_labels <- c("Treated", "Treated $\\times$ Decades Since")

  ses_1 <- GetSEVector(feols(formula,
                             data, cluster = "TERR_ID"))
  
  ses_2 <- GetSEVector(feols(formula,
                             data, cluster = "CIRCLE"))
  
  ses_3 <- GetSEVector(feols(formula,
                             data, conley(100, distance = "spherical")))

  ses_4 <- GetSEVector(feols(formula,
                             data, conley(200, distance = "spherical")))
  
  ses_5 <- GetSEVector(feols(formula,
                             data, conley(400, distance = "spherical")))
  
  lhs_label <- sprintf("\\textbf{%s}", lhs_label)
  
  lhs_row <- c(lhs_label, "", "", "", "", "")
  
  last_row <- c("\\midrule", "", "", "", "", "")


  ses <- lhs_row %>% 
    rbind(cbind(rhs_labels, ses_1, ses_2, ses_3, ses_4, ses_5)) %>% 
    rbind(last_row) %>% 
    as.data.frame()

  return(ses)
}


RobustnessSEs <- function(lhs_label, formula, data, conley_unit = "TERR_ID") {
  rhs_labels <- c("Treated", "Treated $\\times$ Decades Since")

  ses_1 <- GetSEVector(conleyreg(formula,
                                 data, lat = "latitude", lon = "longitude", 
                                 dist_cutoff = 100, 
                                 lag_cutoff = 50,
                                 unit = conley_unit,
                                 time = "year"), type = "conley")
  
  ses_2 <- GetSEVector(conleyreg(formula,
                                 data, lat = "latitude", lon = "longitude", 
                                 dist_cutoff = 100, 
                                 lag_cutoff = 100,
                                 unit = conley_unit,
                                 time = "year"), type = "conley")
  
  ses_3 <- GetSEVector(conleyreg(formula,
                                 data, lat = "latitude", lon = "longitude", 
                                 dist_cutoff = 100, 
                                 lag_cutoff = 200,
                                 unit = conley_unit,
                                 time = "year"), type = "conley")
  
  ses_4 <- GetSEVector(conleyreg(formula,
                                 data, lat = "latitude", lon = "longitude", 
                                 dist_cutoff = 200, 
                                 lag_cutoff = 50,
                                 unit = conley_unit,
                                 time = "year"), type = "conley")
  
  ses_5 <- GetSEVector(conleyreg(formula,
                                 data, lat = "latitude", lon = "longitude", 
                                 dist_cutoff = 200, 
                                 lag_cutoff = 100,
                                 unit = conley_unit,
                                 time = "year"), type = "conley")
  
  ses_6 <- GetSEVector(conleyreg(formula,
                                 data, lat = "latitude", lon = "longitude", 
                                 dist_cutoff = 200, 
                                 lag_cutoff = 200,
                                 unit = conley_unit,
                                 time = "year"), type = "conley")
  
  ses_7 <- GetSEVector(conleyreg(formula,
                                 data, lat = "latitude", lon = "longitude", 
                                 dist_cutoff = 400, 
                                 lag_cutoff = 50,
                                 unit = conley_unit,
                                 time = "year"), type = "conley")
  
  ses_8 <- GetSEVector(conleyreg(formula,
                                 data, lat = "latitude", lon = "longitude", 
                                 dist_cutoff = 400, 
                                 lag_cutoff = 100,
                                 unit = conley_unit,
                                 time = "year"), type = "conley")
  
  ses_9 <- GetSEVector(conleyreg(formula,
                                 data, lat = "latitude", lon = "longitude", 
                                 dist_cutoff = 400, 
                                 lag_cutoff = 200,
                                 unit = conley_unit,
                                 time = "year"), type = "conley")
  
  lhs_label <- sprintf("\\textbf{%s}", lhs_label)
  
  lhs_row <- c(lhs_label, "", "", "", "", "", "", "", "", "")
  
  last_row <- c("\\midrule", "", "", "", "", "", "", "", "", "")
  
  
  ses <- lhs_row %>% 
    rbind(cbind(rhs_labels, ses_1, ses_2, ses_3, ses_4, ses_5, ses_6, ses_7, ses_8, ses_9)) %>% 
    rbind(last_row) %>% 
    as.data.frame()
  
  return(ses)
}


GetSEVector <- function(est, type = "default") {
  
  crit_val <- c(1.645, 1.960, 2.576)  # from student-t distribution
  
  if (type == "default") {
    coeffs <- est$coefficients
    ses <- est$se
  } else if (type == "conley") {
    coeffs <- est[,1]
    ses <- est[,2]
  }

  t <- coeffs/ses
  
  stars <- ifelse(abs(t) > crit_val[1], " (*)", "")
  stars <- ifelse(abs(t) > crit_val[2], " (**)", stars)
  stars <- ifelse(abs(t) > crit_val[3], " (***)", stars)
  
  ses <- format(ses, digits = 1)
  
  ses <- paste0(ses, stars)
  
  return(ses)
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

