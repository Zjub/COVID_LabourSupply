# Windows PowerShell: Rscript --vanilla december_referee_review/work/scripts/empirical_review.R
work <- "december_referee_review/work"
dir.create(file.path(work,"logs"),showWarnings=FALSE,recursive=TRUE)
dir.create(file.path(work,"results"),showWarnings=FALSE,recursive=TRUE)
sink(file.path(work,"logs/empirical_review.log"),split=TRUE)
legacy <- file.path(dirname(.libPaths()[1]),"4.4")
if(dir.exists(legacy)) .libPaths(c(.libPaths(),legacy))
suppressPackageStartupMessages(library(data.table))
root <- "C:/Users/OEM/Documents/GitHub/TVHENZ/e61 Projects/COVID Aust NZ/initial_RDD"
b <- list(); moments <- list()
r <- function(o, alt=FALSE, placebo=FALSE){
 p <- paste0(o, if(alt) "_noJSP" else "", "_by_group 1",if(placebo) "_placebo.csv" else " .csv")
 d<-fread(file.path(root,if(placebo) "2022" else ".",p))
 stopifnot(all(d[,.N,by=date]$N==2L),!anyDuplicated(d[,.(date,nz)]))
 d[]
}
gap<-function(d){
 g<-dcast(d,date+event_time~nz,value.var="prop")
 g[, y:=100*(get("0")-get("1"))]
 g[]
}
pp<-function(m,k,scale=1) c(beta=unname(coef(m)[k])*scale,se=sqrt(diag(vcov(m)))[[k]]*scale)
emit<-function(o, spec, est, n, v=NA_real_, lo=NA_real_,hi=NA_real_){
 b[[length(b)+1]]<<-data.table(outcome=o,spec,estimate=unname(est[1]),se=unname(est[2]),n,total_variance_share=v,lo,hi)
}
save_m<-function(o,s,y) moments[[length(moments)+1]]<<-list(outcome=o,spec=s,mean=mean(y),sd=sd(y),min=min(y),max=max(y),n=length(y))
shapley<-function(d){
 cols<-c("aus","post","treat"); perms<-list(c(1,2,3),c(1,3,2),c(2,1,3),c(2,3,1),c(3,1,2),c(3,2,1))
 mean(vapply(perms,function(p){
  k<-match(3,p); s<-if(k==1) NULL else cols[p[seq_len(k-1)]]
  m<-lm(reformulate(c(s,"treat"),"prop"),d)
  m0<-if(length(s)) lm(reformulate(s,"prop"),d) else lm(prop~1,d)
  (deviance(m0)-deviance(m))/sum((d$prop-mean(d$prop))^2)
 },0.0))
}
for(o in c("JFR","SR")){
 for(a in c(FALSE,TRUE)) for(p in c(FALSE,TRUE)){
  d<-r(o,a,p)
  d<-if(p) d[date>"2022-01-16" & date<"2022-07-01"] else d[date<"2020-07-01"]
  d[, ':='(aus=1-nz,post=as.integer(event_time>0))]
  d[, treat:=aus*post]
  tag<-paste(if(p) "2022" else "2020",if(a) "nonrecipient" else "recipient")
  fit<-lm(prop~aus*post,d)
  st<-pp(fit,"aus:post",100)
  ci<-confint(fit,"aus:post",level=.9)*100
  emit(o,tag,st,nrow(d),shapley(d),ci[1],ci[2])
  save_m(o,tag,d$prop*100)
  g<-gap(d); g[,post:=as.integer(event_time>0)]
  mod<-lm(y~post,g)
  stopifnot(abs(coef(mod)[2]-st[1])<1e-10)
  for(lag in 0:3){
   se<-sqrt(diag(sandwich::NeweyWest(mod,lag=lag,prewhite=FALSE,adjust=TRUE)))[2]
   m<-qt(.95,df.residual(mod))*se
   emit(o,paste(tag,"weekly-gap HAC",lag),c(coef(mod)[2],se),nrow(g),lo=st[1]-m,hi=st[1]+m)
  }
 }
 rec<-gap(r(o)[date<"2020-07-01"])
 other<-gap(r(o,TRUE)[date<"2020-07-01"])
 dd<-merge(rec[,.(date,event_time,y)],other[,.(date,event_time,y)],by=c("date","event_time"))
 dd[, ':='(diff=y.x-y.y,post=as.integer(event_time>0))]
 emit(o,"recipient minus nonrecipient weekly gap",pp(lm(diff~post,dd),"post"),nrow(dd))
 save_m(o,"recipient minus nonrecipient weekly gap",dd$diff)
 d<-r(o)[date<"2020-07-01"]; d[, ':='(aus=1-nz,post=as.integer(event_time>0))]
 d[, jk:=as.integer(date>="2020-04-02" & date<="2020-04-30")]
 fit<-lm(prop~aus*(post+jk),d)
 emit(o,"JobKeeper rest of post",pp(fit,"aus:post",100),nrow(d))
 emit(o,"JobKeeper differential increment",pp(fit,"aus:jk",100),nrow(d))
 g<-gap(d)
 pre<-g[event_time<=0]
 mid<-median(pre$event_time)
 pre[,fake:=as.integer(event_time>mid)]
 emit(o,"midpoint placebo in pre only",pp(lm(y~fake,pre),"fake"),nrow(pre))
 save_m(o,"midpoint placebo in pre only",pre$y)
 emit(o,"pre slope pp / week",pp(lm(y~I(event_time/7),pre),2),nrow(pre))
 h<-gap(r(o)[date<="2020-06-23"])
 if(requireNamespace("rdrobust",quietly=TRUE)){
  cat("\nRD version",as.character(packageVersion("rdrobust")),o,"\n")
  for(sel in c("mserd","cerrd")){
   attempt<-tryCatch(rdrobust::rdrobust(h$y,h$event_time,c=3,p=1,bwselect=sel),error=identity)
   if(inherits(attempt,"error")) cat(sel,conditionMessage(attempt),"\n") else {
    emit(o,paste("RD RBC",sel),c(attempt$coef[1],attempt$se[3]),sum(attempt$N_h),
         lo=attempt$ci[3,1],hi=attempt$ci[3,2])
    print(attempt$bws); print(attempt$N_h)
   }
  }
 }
 for(drop in c(0,2)) for(win in c(Inf,42,28)){
  x<-copy(h[(if(drop) event_time<=0|event_time>14 else TRUE) & abs(event_time-3)<=win])
  x[, ':='(post=as.integer(event_time>=3),t=event_time-3)]
  m<-lm(y~post*t,x)
  spec<-sprintf("RD calendar separate linear: drop %d window %s",drop,win)
  emit(o,spec,pp(m,"post"),nrow(x))
  save_m(o,spec,x$y)
 }
 # Direct model strength as a point-estimate sensitivity: a differential
 # post shift equal to the fitted interaction erases the bracketed claim.
 for(end in c("2020-06-23","2020-06-30","2020-07-16")){
  x<-gap(r(o)[date<=end]);x[,post:=as.integer(event_time>0)]
  emit(o,paste("weekly-gap ending",end),pp(lm(y~post,x),"post"),nrow(x))
  save_m(o,paste("weekly-gap ending",end),x$y)
 }
}
ans<-rbindlist(b)
print(ans,nrows=nrow(ans))
fwrite(ans,file.path(work,"results/empirical_review.csv"))
jsonlite::write_json(moments,file.path(work,"results/empirical_moments.json"),auto_unbox=TRUE,pretty=TRUE)
sink()
