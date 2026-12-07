rm(list = ls())
library(haven)
library(dplyr)
library(fixest)
library(tidyr)
library(msm)
library(EnvStats)

set.seed(120)

Main <- function() {
  territories <- read_dta("drive/fiscal_capacity/output/derived_large/data_main/territories.dta") %>%
    dplyr::select(terr_id, year,
                  fvanish_noext, cities_dir_ln, nbr_length_own_sh,
                  centr, centrXdecade,
                  frac_contr)
  
  num_rep <- 1000

  bern_df <- lapply(seq(0.3, 0.7, 0.1), 
                    GetFraction, terr = territories, 
                    method = "max",
                    type = "bernoulli", num_rep = num_rep)
  bern_df <- do.call(rbind, bern_df)
  names(bern_df) <- c("method", "param", "p_val")
  
  rest_df <- lapply(c("uniform", "lnorm", "norm"), 
                    GetFraction, terr = territories, 
                    method = "max",
                    num_rep = num_rep,
                    par = NULL)
  rest_df <- do.call(rbind, rest_df)
  names(rest_df) <- c("method", "p_val")

  p_val_df <- bind_rows(rest_df, bern_df)
}


GetFraction <- function(terr, num_rep, method, type, par) {
  instr_c <- GetCounterInstr(num_rep, type = type, bern_param = par) # "lnorm", "chi2", "uniform", "bernoulli"
  terr <- GetRandomization(terr, instr_c)
  p_val <- FirstStageFraction(terr, num_rep, method = method)
  
  df <- t(c(type, par, p_val)) %>% as.data.frame()
  return(df)
}

GetCounterInstr <- function(num_rep, type = c("uniform", "lnorm", "norm", "chi2", "bernoulli"),
                            bern_param = NULL) {
  #num_rep <- 20
  help <- read.csv("drive/fiscal_capacity/source/raw/data_raw/imperial_tax.csv") 
  help <- help %>% mutate(id_month = rownames(help))
  help_vec <- help %>% pull(year) %>% as.numeric()
  
  num_requests <- length(help_vec)
  start_year <- 1521
  end_year <- 1740
  
  # Log-Normal
  lnorm <- elnorm(help_vec, method = "mvue")
  lnorm_mean <- lnorm$parameters[1]
  lnorm_sd <- lnorm$parameters[2]

  # Normal
  norm_mean <- mean(help_vec)
  norm_sd <- sd(help_vec)
  
  help_sim <- replicate(num_rep, run_sample(num_requests,
                                            start_year, end_year,
                                            norm_mean, norm_sd, 
                                            lnorm_mean, lnorm_sd,
                                            type,
                                            bern_param))
  
  
  help_sim <- apply(help_sim, 2, sort)
  help_sim <- as.data.frame(help_sim)
  
  help_all <- help %>% 
    rename(V0 = year) %>% 
    select(id_month, V0) %>% 
    bind_cols(help_sim)

  long <- help_all %>% gather(iteration, year, -c(id_month))
  long <- long %>% 
    left_join(help %>% select(id_month, months), by = "id_month") %>% 
    select(-id_month)
  
  wide <- long %>% 
    pivot_wider(names_from = iteration, values_from = months)
  
  wide <- wide %>% 
    mutate_all(~replace(., is.na(.), 0)) %>%
    mutate(across(starts_with('V'),  ~as.numeric(.))) %>% 
    arrange(year)
  
  return(wide)
}

run_sample <- function(num_requests, start_year, end_year,
                       norm_mean, norm_sd, 
                       lnorm_mean, lnorm_sd,
                       type = c("uniform", "lnorm", "norm", "bernoulli"),
                       bern_param){
  
  vector_trunc <- 0
  while(vector_trunc == 0) {
    if (type == "uniform") {
      request_vector <- sample(start_year:end_year, num_requests, replace=F) # uniform
    } else if (type == "lnorm") {
      request_vector <- round(rlnormTrunc(num_requests, meanlog = lnorm_mean, sdlog = lnorm_sd,
                                          min = start_year, max = end_year))  # log normal
    } else if (type == "norm") {
      request_vector <- round((rtnorm(num_requests, mean = norm_mean, sd = norm_sd,
                                      lower=start_year, upper=end_year))) # trunc normal
    } else if (type == "bernoulli") {
      request_vector <- round((rtbern(num_requests, lambda = bern_param,
                                      lower=start_year, upper=end_year)))
    }

    if (length(unique(request_vector)) == num_requests & min(request_vector) >= start_year &
        max(request_vector) <= end_year) {vector_trunc <- 1}
  }
  
  return(request_vector)
}

rtbern <- function(num_requests, lambda = bern_param, lower, upper) {
  cdf_bernoulli <- function(x) {
    if (lambda == 0.5) {
      x
    } else {
      ((lambda)^x*(1-lambda)^(1-x)+lambda-1)/(2*lambda-1)
    }
  }
  
  cdf_inv <- function(x)optimise(\(y)(cdf_bernoulli(y)-x)^2,c(0,1) )[[1]]
  r_flc <- function(n) sapply(runif(n), cdf_inv)
  
  sim <- round(r_flc(num_requests)*(upper-lower+1) + lower)
  
  return(sim)
}


GetRandomization <- function(terr, instr_c) {
  terr <- terr %>% left_join(instr_c, by = "year") %>% 
    mutate(across(starts_with('V'), ~replace(., is.na(.), 0)))
  
  terr <- terr %>% 
    mutate_at(vars(starts_with("V")), ~log(. + 1)) %>% 
    mutate_at(vars(starts_with("V")), ~.*frac_contr) %>% 
    arrange(terr_id, year) %>% 
    group_by(terr_id) %>% 
    mutate_at(vars(starts_with("V")), list(max = cummax, sum = cumsum)) %>%
    ungroup
  
  terr <- terr %>% 
    mutate(frac_contrXmonths_max_ln = V0_max,
           frac_contrXmonths_sum_ln = V0_sum) %>% 
    select(-V0_max, -V0_sum) %>% 
    mutate(frac_contrXmonths_max_ln_exp = rowMeans(select(terr, ends_with("_max"))),
           frac_contrXmonths_sum_ln_exp = rowMeans(select(terr, ends_with("_sum"))))
  
  return(terr) 
}


FirstStageFraction <- function(terr, num_rep, method) {
  formula_string <- sprintf("centr ~ frac_contrXmonths_%s_ln | terr_id + year", method)
  formula <- as.formula(formula_string)
  est <- feols(formula, terr)
  t_orig <- abs(est$coefficients[1]/est$se[1])
  
  t_list <- NULL
  for (instr in 1:num_rep) {
    formula_string <- sprintf("centr ~ V%s_%s | terr_id + year", instr, method)   
    formula <- as.formula(formula_string)
    est <- feols(formula, terr)
    t_sim <- abs(est$coefficients[1]/est$se[1])
    t_list <- c(t_list, t_sim)
  }
  
  t_ind <- ifelse(t_list > t_orig, 1, 0)
  
  return(mean(t_ind))
}



Main()
