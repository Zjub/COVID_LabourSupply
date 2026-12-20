# Run from SAM. Uses the cleared weekly inputs and the paper's RDD specification.
legacy <- file.path(dirname(.libPaths()[1]), "4.4")
if (dir.exists(legacy)) .libPaths(c(.libPaths(), legacy))
library(data.table)
out <- "model16_sensitivity/results"
weekly <- fread(file.path(out, "prediction_checks_model_weeks.csv"))
observed <- rbindlist(lapply(c(finding="JFR", separation="SR"), function(prefix) {
  d <- fread(file.path("figure_refresh/inputs/cleared", paste0(prefix,"_by_group 1 .csv")))
  d <- d[date >= "2020-01-16" & date <= "2020-06-23"]
  stopifnot(!anyDuplicated(d[, .(event_time,nz)]))
  z <- dcast(d, event_time ~ nz, value.var="prop")
  z[, .(event_day=event_time, outcome=if (prefix=="JFR") "finding" else "separation",
         gap=100*(get("0")-get("1")))]
}))
model <- melt(weekly, id.vars=c("common_pct","amplitude","scenario","event_day"),
              variable.name="outcome", value.name="gap")
obs_ids <- unique(observed$event_day)
model <- model[event_day %in% obs_ids]
stopifnot(all(model[, .N, by=.(common_pct, amplitude, scenario, outcome)]$N == length(obs_ids)))
both <- rbindlist(list(observed[, scenario:="data"],model),fill=TRUE)

rdd <- function(y,x,drop) {
  include <- if (drop) x <= 0 | x > 14 else rep(TRUE,length(x))
  t <- x[include] - 3
  post <- t >= 0
  # Equivalent to the unweighted linear fits that produce the rdplot jump.
  # This also handles the deliberately flat model pre-period without bin warnings.
  unname(coef(lm(y[include] ~ t*post))["postTRUE"])
}
timing <- both[order(event_day), {
  pre <- mean(gap[event_day<=0])
  early <- mean(gap[event_day>0 & event_day<=14])-pre
  later <- mean(gap[event_day>14])-pre
  .(full_rdd=rdd(gap,event_day,0), trimmed_rdd=rdd(gap,event_day,2),
    first_two=early, subsequent=later, late_minus_early=later-early,
    post_slope_pp_per_week=unname(coef(lm(gap ~ I(event_day/7),
                                             subset=event_day>0))[2]),
    trimmed_post_slope_pp_per_week=unname(coef(lm(gap ~ I(event_day/7),
                                                     subset=event_day>14))[2]))
}, by=.(scenario,common_pct,amplitude,outcome)]
stopifnot(all(abs(timing[scenario=="data" & outcome=="finding",
                        c(full_rdd,trimmed_rdd)]-c(-1.689949,-1.483274))<1e-6),
          all(abs(timing[scenario=="data" & outcome=="separation",
                         c(full_rdd,trimmed_rdd)]-c(5.063609,7.131449))<1e-6))
fwrite(timing,file.path(out,"prediction_checks_timing.csv"))
print(timing[scenario=="data" | (common_pct %in% c(0,20) & amplitude %in% c(.15,.30))])
