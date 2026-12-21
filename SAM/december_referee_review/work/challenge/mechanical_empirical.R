# Independent check from repository inputs, not the first-pass script/output.
args <- commandArgs(trailingOnly=TRUE)
stopifnot(length(args)==1L)
for (outcome in c("JFR","SR")) {
  x <- read.csv(file.path(args[1],paste0(outcome,"_by_group 1 .csv")))
  x$date <- as.Date(x$date)
  x$aus <- as.integer(x$nz == 0)
  x$post <- as.integer(x$date > "2020-03-19")
  d <- subset(x,date >= "2020-01-16" & date < "2020-07-01")
  fit <- lm(I(100*prop) ~ aus*post,data=d)
  cat(outcome,"headline n, estimate and SE:",nobs(fit),coef(fit)[4],sqrt(vcov(fit)[4,4]),"\n")
  d <- subset(x,date >= "2020-01-16" & date <= "2020-06-23")
  a <- subset(d,aus==1)
  n <- subset(d,aus==0)
  stopifnot(identical(a$date,n$date),identical(a$event_time,n$event_time))
  p <- data.frame(t=a$event_time-3,y=100*(a$prop-n$prop))
  p$post <- as.integer(p$t>0)
  for (spec in c("full","omit","28days")) {
    z <- switch(spec,full=p,omit=subset(p,t<0 | t>11),`28days`=subset(p,abs(t)<=28))
    r <- lm(y~post*t,data=z)
    cat(outcome,spec,nobs(r),coef(r)[2],sqrt(vcov(r)[2,2]),"\n")
  }
}
