# Rebuild from the cleared aggregate releases; no linked records required.
# Rscript figure_refresh/cleared_appendix.R [COVID Aust NZ directory]
args <- commandArgs(trailingOnly=TRUE)
root <- if (length(args)) args[1] else "C:/Users/OEM/Documents/GitHub/TVHENZ/e61 Projects/COVID Aust NZ"
legacy <- file.path(dirname(.libPaths()[1]), "4.4")
if (dir.exists(legacy)) .libPaths(c(.libPaths(), legacy))
library(data.table)
library(ggplot2)
library(theme61)
set <- "figure_refresh/figures"
read_rdd <- function(f) fread(file.path(root,"initial_RDD",f))
early <- as.IDate("2020-04-02")
late <- as.IDate("2020-04-30")
cut <- as.IDate("2020-03-19")
outcomes <- c(JFR="Job finding",SR="Separation")
cols <- c("Job finding"="#0D8982", "Separation"="#ED7F00")
theme_paper <- function() theme_e61(legend="none",aspect_ratio=NULL)
save_plot <- function(p,f) ggplot2::ggsave(file.path(set,f),p,device=cairo_pdf,
                                          width=7,height=3.45,bg="white")

weekly <- setNames(lapply(names(outcomes),function(o) {
  r <- read_rdd(paste0(o,"_by_group 1 .csv"))
  stopifnot(!anyDuplicated(r[,.(date,nz)]))
  r[, aus:=as.integer(nz==0)]
  r[, post:=as.integer(date>cut)]
  r[, outcome:=outcomes[[o]]]
  r[]
}), names(outcomes))
gaps <- rbindlist(lapply(weekly,function(r) {
  g <- dcast(r,date+post+outcome~nz,value.var="prop")
  g[,gap:=100*(get("0")-get("1"))]
  g[,change:=gap-mean(gap[post==0])]
  g[]
}))
phase <- gaps[date < "2020-07-01", .(change=mean(change),weeks=.N),
   by=.(outcome,phase=fcase(!post,"Pre-announcement",date<early,"First post week",
                          date<=late,"First JobKeeper month",default="Subsequent weeks"))]
print(phase)
range_check <- rbindlist(lapply(names(weekly),function(o) {
  r <- weekly[[o]]
  g <- gaps[outcome==outcomes[[o]]]
  rbindlist(lapply(c("2020-06-23","2020-06-30","2020-07-16"),function(end) {
    x <- g[date<=end]
    m <- lm(gap~post,x)
    loo <- vapply(seq_len(nrow(x)), function(i) unname(coef(lm(gap~post,x[-i]))[2]), 0.0)
    d <- r[date<=end]
    w <- d[[if (o=="JFR") "stock_out" else "stock_in"]]
    data.table(outcome=outcomes[[o]],end,estimate=unname(coef(m)[2]),min_loo=min(loo),max_loo=max(loo),
               weighted=100*unname(coef(lm(prop~aus*post,d,weights=w))[4]),
               hac1=sqrt(diag(sandwich::NeweyWest(m,lag=1,prewhite=FALSE,adjust=TRUE)))[[2]],
               hac2=sqrt(diag(sandwich::NeweyWest(m,lag=2,prewhite=FALSE,adjust=TRUE)))[[2]])
  }))
}))
fwrite(phase,file.path("figure_refresh","cleared_appendix_phases.csv"))
fwrite(range_check,file.path("figure_refresh","cleared_appendix_windows.csv"))
gp <- gaps[date<"2020-07-01"]
p <- ggplot(gp,aes(date,change,colour=outcome)) +
  annotate("rect",xmin=early-3.5,xmax=late+3.5,ymin=-Inf,ymax=Inf,fill="#0D8982",alpha=.10) +
  geom_hline(yintercept=0,colour="grey45",linewidth=.35) +
  geom_vline(xintercept=as.IDate("2020-03-22"),linetype="dashed",colour="grey45") +
  geom_line(linewidth=.65) + geom_point(size=1.25) +
  scale_colour_manual(values=cols) +
  scale_x_date(date_breaks="1 month",date_labels="%b") +
  scale_y_continuous(expand=expansion(mult=c(.09,.15))) +
  ggplot2::labs(x=NULL,y="Change from pre-announcement gap (pp)",
                caption="Dashed line: Supplement announcement. Shading: first JobKeeper month as defined in the regression.\nSource: ABS and e61; cleared weekly series.") +
  theme_paper() +
  plab(c("Separation","Job finding"), x=as.Date(c("2020-05-04","2020-05-04")),
       y=c(7.4,-3.4),colour=unname(cols[c("Separation","Job finding")]),auto_position=FALSE)
save_plot(p,"cleared_weekly_gap_timing.pdf")

bal <- rbindlist(lapply(c(spouse="Reports a spouse",sex="Male"),function(n) {
  is_spouse <- n=="Reports a spouse"
  r <- read_rdd(if (is_spouse) "spouse_balance.csv" else "sex_balance.csv")
  r[, flag:=if (is_spouse) spouse==1 else combined_gender==1]
  r[, .(characteristic=n, recipient=100*sum(result_data[flag])/sum(result_data),
        full=100*sum(matched_data[flag])/sum(matched_data)),by=nz]
}))
print(bal)
fwrite(bal,file.path("figure_refresh","cleared_appendix_balance.csv"))
bp <- melt(bal,id.vars=c("nz","characteristic"),variable.name="sample",value.name="share")
bp[, sample:=factor(sample,levels=c("recipient","full"),labels=c("Recipient comparison","Full matched sample"))]
bp[, country:=ifelse(nz==0,"Australia","New Zealand")]
bc <- c(Australia="#0D8982","New Zealand"="#087A9B")
p <- ggplot(bp,aes(sample,share,fill=country)) +
  geom_col(position=position_dodge(.75),width=.65) + facet_wrap(~characteristic) +
  scale_fill_manual(values=bc) + scale_y_continuous(limits=c(0,72),breaks=seq(0,60,20)) +
  ggplot2::labs(x=NULL,y="Share of group (%)",caption="Source: ABS and e61; cleared balance release 0269.") +
  theme_paper()
for (panel in unique(bp$characteristic)) {
  p <- p + plab(names(bc),x=c(1,1),y=c(69,63),colour=unname(bc),
                panel=list(characteristic=panel),auto_position=FALSE)
}
save_plot(p,"cleared_spouse_sex_balance.pdf")

regions <- rbindlist(lapply(c("VIC","nonVIC"),function(region)
  rbindlist(lapply(names(outcomes),function(o)
    rbindlist(lapply(c("Recipients","Non-recipients"),function(sample) {
      suffix <- if (sample=="Recipients") "" else "_noJSP"
      r <- read_rdd(paste0("VIC/",region,"_July_",o,suffix,".csv"))
      g <- dcast(r,date~nz,value.var="prop")
      g[,gap:=100*(get("0")-get("1"))]
      g[,.(region,outcome=outcomes[[o]],sample,
           june=mean(gap[date>"2020-06-25"])-mean(gap[date<="2020-06-25"]),
           july=mean(gap[date>"2020-07-21"])-mean(gap[date<="2020-07-21"]))]
    }))
  ))
))
print(regions)
fwrite(regions,file.path("figure_refresh","cleared_appendix_regional.csv"))

read_gaps <- function(tag,period) {
  rbindlist(lapply(names(outcomes),function(o) {
    f <- paste0(o,if(tag=="Non-recipient panel") "_noJSP" else "",
                if(period=="September") "_by_group 2 .csv" else "_by_group 1_placebo.csv")
    r <- read_rdd(if(period=="September") f else file.path("2022",f))
    stopifnot(!anyDuplicated(r[,.(date,nz)]), all(r[, .N,by=date]$N==2L))
    g <- dcast(r,date+event_time~nz,value.var="prop")
    g[,.(date,event_time,gap=100*(get("0")-get("1")),outcome=outcomes[[o]],panel=tag)]
  }))
}
panels <- c("Recipient panel","Non-recipient panel")
step <- as.IDate("2020-09-25")
s <- rbindlist(lapply(panels,read_gaps,period="September"))[date>="2020-08-01" & date<="2020-11-26"]
sep_stats <- s[,.(pre_weeks=sum(date<step),post_weeks=sum(date>=step),
                   before=mean(gap[date<step]),after=mean(gap[date>=step])),by=.(panel,outcome)]
sep_stats[,change:=after-before]
stopifnot(all(sep_stats$pre_weeks==8,sep_stats$post_weeks==9))
fwrite(sep_stats,"figure_refresh/cleared_appendix_september.csv")
pc <- c("Recipient panel"="#0D8982","Non-recipient panel"="#087A9B")
p <- ggplot(s,aes(date,gap,colour=panel)) +
  geom_hline(yintercept=0,colour="grey60",linewidth=.3) +
  geom_vline(xintercept=step,linetype="dashed",colour="grey45") +
  geom_line(linewidth=.7) + geom_point(size=1.3) +
  facet_wrap(~outcome) + scale_colour_manual(values=pc) +
  scale_x_date(date_breaks="1 month",date_labels="%b") +
  scale_y_continuous(expand=expansion(mult=c(.1,.22))) +
  ggplot2::labs(x=NULL,y="Australian minus NZ rate (pp)",
    caption="Dashed line: 25 September Supplement reduction. Source: ABS and e61; cleared mid-year files.") +
  theme_paper()
for(o in names(cols)){
  p <- p + plab(names(pc),x=as.Date(rep("2020-08-07",2)),y=c(3.75,3.15),
                panel=list(outcome=o),colour=unname(pc),auto_position=FALSE)
}
save_plot(p,"cleared_september_stepdown.pdf")

z <- rbindlist(lapply(panels,read_gaps,period="2022"))[date>"2022-01-16" & date<"2022-07-01"]
placebo <- z[,{
  # Preserve the exact IID SE convention in the existing table: two cells per week.
  # An equivalent regression on the weekly gap reproduces point estimates; use the
  # original cells below for the reported IID SEs.
  .(weeks=.N, estimate=mean(gap[event_time>0])-mean(gap[event_time<=0]))
},by=.(panel,outcome)]
for(i in seq_len(nrow(placebo))){
  tag <- placebo$panel[i]
  o <- names(outcomes)[match(placebo$outcome[i],outcomes)]
  f <- paste0("2022/",o,if(tag==panels[2]) "_noJSP" else "","_by_group 1_placebo.csv")
  v <- read_rdd(f)[date>"2022-01-16" & date<"2022-07-01"]
  v[, ':='(aus=1-nz,post=as.integer(event_time>0))]
  m <- lm(prop~aus*post,v)
  stopifnot(abs(placebo$estimate[i]-100*coef(m)[4])<1e-8)
  placebo[i, iid_se:=100*sqrt(diag(vcov(m)))[4]]
}
stopifnot(all(placebo$weeks==24),
          identical(round(placebo[panel==panels[1],estimate],2),c(-.23,-.76)))
fwrite(placebo,"figure_refresh/cleared_appendix_placebo_2022.csv")
print(sep_stats)
print(placebo)

# Exploratory release 0216: reproduce the old board script's group order only.
# Kept separate from paper figures pending confirmation of the sample definition.
path <- file.path(root,"Cleared data","2021-097_o_0216_cleared")
surv <- rbindlist(lapply(list.files(path,pattern="^surv_fit_2020_.*csv$",full.names=TRUE),
  function(f) {
    x <- fread(f)
    x[,month:=as.integer(sub(".*_(\\d{2})\\.csv$","\\1",basename(f)))]
    x[,.(month,time,gap=100*(survival_prob.2-survival_prob.1))]
  }))
surv <- surv[time %in% seq(35,98,7),.(gap=mean(gap)),
             by=.(time,period=fcase(month<=2,"Jan-Feb",month<=6,"Mar-Jun",default="Jul-Oct"))]
sc <- c("Jan-Feb"="#0D8982","Mar-Jun"="#087A9B","Jul-Oct"="#B35500")
p <- ggplot(surv,aes(time,gap,colour=period)) + geom_line(linewidth=.75) +
  scale_colour_manual(values=sc) + scale_x_continuous(breaks=seq(35,98,14),limits=c(35,114)) +
  scale_y_continuous(expand=expansion(mult=c(.12,.07))) +
  ggplot2::labs(x="Days from job exit",y="Difference in non-employment probability (pp)",
    caption="Release 0216. Equal-weighted monthly cohorts; period labels denote entry month.\nGroup order follows the archived board script; sample provenance requires confirmation.") +
  theme_paper() +
  plab(names(sc),x=rep(100,3),y=surv[time==98,gap[match(names(sc),period)]],
       colour=unname(sc),auto_position=FALSE)
ggplot2::ggsave("figure_refresh/survival_0216_provisional.pdf",p,device=cairo_pdf,width=7,height=3.45,bg="white")
fwrite(surv,file.path("figure_refresh","cleared_appendix_survival_provisional.csv"))
