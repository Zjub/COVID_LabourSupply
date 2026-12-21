cli <- commandArgs(trailingOnly=TRUE)
stopifnot(length(cli)==2)
src <- cli[[1]]
out <- cli[[2]]
sink(file.path(out,"challenge-rebuild.log"), split=TRUE)
cat("Command:", paste(commandArgs(), collapse=" "), "\n")

read_gap <- function(metric, non=FALSE) {
  p <- paste0(metric, if (non) "_noJSP" else "", "_by_group 1 .csv")
  d <- read.csv(file.path(src,p), check.names=FALSE)
  a <- d[d$nz==0,c("date","event_time","prop")]
  n <- d[d$nz==1,c("date","event_time","prop")]
  stopifnot(!anyDuplicated(a$date),!anyDuplicated(n$date),setequal(a$date,n$date))
  w <- merge(a,n,by=c("date","event_time"),suffixes=c("_au","_nz"))
  stopifnot(nrow(d)==2*nrow(w))
  w$gap <- (w$prop_au-w$prop_nz)*100
  w
}
at_cut <- function(s, after) {
  x <- s$event_time[after]-3
  y <- s$gap[after]
  slope <- sum((x-mean(x))*(y-mean(y)))/sum((x-mean(x))^2)
  mean(y)-mean(x)*slope
}
for (metric in c("JFR","SR")) {
  g <- read_gap(metric)
  z <- g[g$date < "2020-07-01",]
  post <- z$event_time>0
  did <- mean(z$gap[post])-mean(z$gap[!post])
  expected <- if(metric=="JFR") -1.71 else 3.72
  stopifnot(nrow(z)==24,round(did,2)==expected)
  other <- read_gap(metric,TRUE)
  p <- other[match(z$date,other$date),]
  stopifnot(!anyNA(p$date),all(p$event_time==z$event_time))
  diff <- z$gap-p$gap
  cat(metric,"cells",nrow(z)*2,"DiD",did,"DDD descriptive",mean(diff[post])-mean(diff[!post]),"\n")
  jk <- z$date>="2020-04-02" & z$date<="2020-04-30"
  cat("  Post excluding JK-month",mean(z$gap[post&!jk])-mean(z$gap[!post]),"\n")
  tol <- if(metric=="JFR") c(-1.69,-1.48) else c(5.06,7.13)
  for (id in seq_len(3)) {
    s <- g[g$date <= "2020-06-23",]
    if(id==2) s <- s[s$event_time<=0 | s$event_time>14,]
    if(id==3) s <- s[abs(s$event_time-3)<=28,]
    right <- s$event_time>=3
    jump <- at_cut(s,right)-at_cut(s,!right)
    if(id!=3) stopifnot(round(jump,2)==tol[id])
    cat("  Calendar RD cases full/donut28not/short =",id,"pre/post",sum(!right),sum(right),"jump",jump,"\n")
  }
}
for(f in c("VIC_July_JFR.csv","nonVIC_July_JFR.csv")){
  d <- read.csv(file.path(src,"VIC",f))
  d$aus <- 1-d$nz
  for(cut in c("2020-06-23","2020-06-25","2020-07-21")){
    d$post<-as.integer(d$date>cut)
    cat("regional",f,cut,"estimate in pp",100*coef(lm(prop~aus*post,d))[4],"\n")
  }
}
sink()
