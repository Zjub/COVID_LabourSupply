# Usage: Rscript make_figures_new.R [cleared initial_RDD dir] [model results dir]
# With no arguments this uses the bundled, explicitly selected source files.
script <- sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE))
root <- dirname(normalizePath(script))
args <- commandArgs(trailingOnly = TRUE)
source_dir <- if (length(args)) args[1] else file.path(root, "inputs", "cleared")
model_dir <- if (length(args) >= 2) args[2] else file.path(root, "inputs", "model")
legacy_library <- file.path(dirname(.libPaths()[1]), "4.4")
if (dir.exists(legacy_library)) .libPaths(c(.libPaths(), legacy_library))
suppressPackageStartupMessages({
  library(ggplot2)
  library(theme61)
  library(data.table)
  library(patchwork)
})
stopifnot(packageVersion("theme61") >= "0.8.0")
out <- file.path(root, "figures")
dir.create(out, showWarnings = FALSE)
records <- list()
catalogue <- list()
colours <- c(Australia = "#0D8982", "New Zealand" = "#66CED6")
palette_samples <- c("Matched recipients" = "#0D8982", "All matched" = "#66CED6",
                     "Initial sample" = "#ED7F00")
pct <- scales::label_percent(accuracy = 1)
theme_paper <- function() theme_e61(legend = "none", aspect_ratio = NULL)

# Put names inside each panel, above the data, using the package's labels.
label_series <- function(plot, colours, x, top, spacing, panel = NULL, size = 3.5) {
  labs <- data.table(label = names(colours), x = rep(x, length(colours)),
                     y = top - spacing * (seq_along(colours) - 1))
  plot + theme61::plab(labs$label, x = labs$x, y = labs$y, colour = unname(colours),
                      panel = panel, size = size, auto_position = FALSE)
}
save_chart <- function(name, plot, data, source, width = 5.2, height = 3.25,
                       ext = "pdf", provenance = "source data") {
  stopifnot(nrow(data) > 0, is.null(records[[name]]))
  file <- paste0(name, "_new.", ext)
  path <- file.path(out, file)
  if (ext == "pdf") {
    ggplot2::ggsave(path, plot, device = cairo_pdf, width = width, height = height, bg = "white")
  } else {
    # Render from a vector canvas so PNG text uses the same physical sizing as PDF.
    svg <- tempfile(fileext = ".svg")
    on.exit(unlink(svg), add = TRUE)
    ggplot2::ggsave(svg, plot, device = svglite::svglite, width = width, height = height,
                   bg = "white")
    rsvg::rsvg_png(svg, file = path, width = round(width * 320), height = round(height * 320))
  }
  records[[name]] <<- data.table(figure = name, provenance = provenance, data)
  catalogue[[name]] <<- data.table(figure = name, replacement = file,
                                    source = source, provenance = provenance)
  message("Saved ", file)
}
read_input <- function(name) as.data.table(read.csv(file.path(source_dir, name),
                                                   check.names = TRUE))
read_rates <- function(name) {
  z <- read_input(name)
  stopifnot(all(z$nz %in% 0:1), !anyDuplicated(z[, .(date, nz)]))
  z[, .(date = as.Date(date), group = ifelse(nz == 0, "Australia", "New Zealand"),
        value = prop, event_time)]
}

rate_chart <- function(name, z, source, outcome = "Job-finding rate", ext = "pdf",
                       cutoff = "2020-03-19", split = cutoff, start = NULL, end = NULL,
                       end_plot = NULL, start_after = NULL, from_pdf = FALSE,
                       marker = "Announcement", pre_style = "dotted") {
  z <- copy(z)
  z[, date := as.Date(date)]
  if (!is.null(end_plot)) z <- z[date < as.Date(end_plot)]
  if (!is.null(start_after)) z <- z[date > as.Date(start_after)]
  if (!"panel" %in% names(z)) z[, panel := ""]
  z[, panel := factor(panel, levels = unique(panel))]
  z[, kind := "weekly"]
  if (from_pdf) {
    means <- unique(z[, .(panel, group, pre, post)])
    pre <- means[, .(panel, group, value = pre, kind = "pre-period average")]
    post <- means[, .(panel, group, value = post, kind = "post-period average")]
  } else {
    pre <- z[date <= as.Date(split), .(value = mean(value), kind = "pre-period average"),
             by = .(panel, group)]
    post <- z[date > as.Date(split), .(value = mean(value), kind = "post-period average"),
              by = .(panel, group)]
  }
  pre[, c("date", "end_date") := .(if (is.null(start)) min(z$date) else as.Date(start), as.Date(cutoff))]
  post[, c("date", "end_date") := .(as.Date(cutoff), if (is.null(end)) max(z$date) else as.Date(end))]
  means <- rbind(pre, post)
  marker_data <- data.table(date = as.Date(cutoff), kind = marker)
  count <- uniqueN(z$panel)
  plot <- ggplot(z, aes(date, value, colour = group)) +
    geom_vline(xintercept = as.Date(cutoff), colour = "grey45", linetype = "dashed") +
    geom_line(linewidth = .65) +
    geom_segment(data = means, aes(xend = end_date, yend = value, linetype = kind),
                 linewidth = .8) +
    scale_linetype_manual(values = c("pre-period average" = pre_style,
                                     "post-period average" = "dashed"), guide = "none") +
    scale_colour_manual(values = colours) +
    scale_y_continuous(labels = pct, limits = c(0, NA)) +
    scale_x_date(date_breaks = if (name == "Victoria_JFR") "2 months" else "1 month",
                 date_labels = "%b") +
    ggplot2::labs(x = NULL, y = outcome, colour = NULL,
         caption = paste0("Vertical line: ", marker,
           ". ", if (pre_style == "dotted") "Dotted: pre-period mean. Dashed: post-period mean."
           else "Dashed horizontal lines: period means.", "\nSource: ABS and e61.")) + theme_paper()
  if (count > 1) plot <- plot + facet_wrap(~panel, ncol = 2)
  top <- max(c(z$value, means$value), na.rm = TRUE)
  x <- min(z$date) + round(as.numeric(max(z$date) - min(z$date)) * .09)
  for (panel_name in levels(z$panel)) {
    plot <- label_series(plot, colours, x, top * 1.30, top * .15,
                         if (count > 1) list(panel = panel_name) else NULL)
  }
  dat <- rbindlist(list(z[, .(panel, group, date, value, kind)], means, marker_data),
                   use.names = TRUE, fill = TRUE)
  save_chart(name, plot, dat, source, width = if (count > 1) 8 else 5.2,
             height = if (count > 2) 5.8 else 3.25, ext = ext,
             provenance = if (from_pdf) "original PDF vectors (rounded)" else "source data")
}

main_specs <- data.table(
  name = c("JFR_level_diff","SR_level_diff","JFR_level_diffnoJSP","SR_level_diffnoJSP",
           "JFR_2022","SR_2022"),
  input = c("JFR_by_group 1 .csv","SR_by_group 1 .csv","JFR_noJSP_by_group 1 .csv",
            "SR_noJSP_by_group 1 .csv","2022/JFR_by_group 1_placebo.csv",
            "2022/SR_by_group 1_placebo.csv"),
  ext = c("pdf","pdf","png","png","pdf","pdf"))
for (i in seq_len(nrow(main_specs))) {
  a <- main_specs[i]
  placebo <- grepl("2022", a$name)
  year <- if (placebo) "2022" else "2020"
  rate_chart(a$name, read_rates(a$input), a$input,
    outcome = if (startsWith(a$name, "SR")) "Separation rate" else "Job-finding rate",
    ext = a$ext, cutoff = paste0(year, "-03-19"), start = paste0(year, "-01-16"),
    end = paste0(year, "-06-23"), end_plot = paste0(year, "-07-01"),
    start_after = if (placebo) "2022-01-16" else NULL,
    marker = if (placebo) "Placebo date" else "Announcement week",
    pre_style = if (placebo) "dashed" else "dotted")
}
vic_files <- c("VIC/VIC_July_JFR.csv", "VIC/nonVIC_July_JFR.csv")
vic <- rbindlist(Map(function(file, panel) read_rates(file)[, panel := panel],
                     vic_files, c("Victoria", "Rest of Australia")))
rate_chart("Victoria_JFR", vic, paste(vic_files, collapse = "; "),
           cutoff = "2020-06-25", split = "2020-06-23", marker = "25 June 2020",
           start = "2020-04-02", end = "2020-11-26")
subgroups <- fread(file.path(root, "inputs", "subgroup_pdf_coordinates.csv"))
for (id in unique(subgroups$figure)) {
  rate_chart(id, subgroups[figure == id], paste0("Original manuscript figure ", id, ".pdf"),
             from_pdf = TRUE, marker = "Announcement week")
}

# Original March estimation window and separate linear fits at 22 March
# (event day 3 relative to the weekly date reference, 19 March).
for (prefix in c("JFR","SR")) {
  input <- paste0(prefix, "_by_group 1 .csv")
  d <- dcast(read_rates(input), date + event_time ~ group, value.var = "value")
  d <- d[date >= as.Date("2020-01-16") & date <= as.Date("2020-06-23")]
  d[, gap := Australia - get("New Zealand")]
  for (drop in c(0,2)) {
    z <- if (drop) d[event_time <= 0 | event_time > 14] else copy(d)
    fit <- rdrobust::rdplot(z$gap, z$event_time, c = 3, p = 1,
                            nbins = c(9,36-drop), hide = TRUE)
    bins <- as.data.table(fit$vars_bins)[, .(x = rdplot_mean_x, value = rdplot_mean_y,
                                            kind = "bin mean")]
    lines <- as.data.table(fit$vars_poly)[, .(x = rdplot_x, value = rdplot_y)]
    if (anyDuplicated(lines$x)) {
      k <- which(diff(lines$x) <= 0)[1]
      lines[, side := ifelse(.I <= k, "pre", "post")]
    } else {
      lines[, side := ifelse(x < 3, "pre", "post")]
    }
    lines[, kind := "fit"]
    limits <- lines[x == 3][match(c("pre", "post"), side), value]
    stopifnot(length(limits) == 2L, all(is.finite(limits)))
    jump <- diff(limits)
    baseline <- mean(z[event_time < 3, Australia])
    effect_label <- sprintf("Estimated jump: %+.1f pp (%+.0f%%)", 100 * jump, 100 * jump / baseline)
    y_range <- range(c(bins$value, lines$value))
    label_x <- 3 + .035 * diff(range(lines$x))
    label_y <- y_range[1] - .12 * diff(y_range)
    avg <- mean(z$gap)
    label <- if (prefix == "SR") "Separation-rate gap (pp)" else "Job-finding-rate gap (pp)"
    plot <- ggplot(bins, aes(x, value)) +
      geom_hline(yintercept = avg, colour = "grey55", linetype = "dotted") +
      geom_vline(xintercept = 3, colour = "grey40", linetype = "dashed") +
      geom_line(data = lines, aes(group = side), colour = colours[1], linewidth = .75) +
      geom_point(colour = colours[1], size = 1.55) +
      scale_y_continuous(labels = function(x) scales::label_number(accuracy = 1)(100*x)) +
      ggplot2::labs(x = "Days relative to 19 March 2020", y = label,
           caption = paste0("Points: bin means. Lines: fitted trends.\n",
                            "% relative to the pre-cutoff Australian rate. Source: ABS and e61.")) +
      theme_paper() +
      theme61::plab(effect_label, x = label_x, y = label_y,
                    colour = unname(colours[1]), auto_position = FALSE)
    suffix <- if (!drop) "" else if (prefix == "SR") "_2period_drop" else "2period_drop"
    save_chart(paste0(prefix,"1",suffix), plot,
      rbindlist(list(bins, lines, z[, .(date, x = event_time, value = gap, kind = "weekly input")],
                     data.table(x = 3, kind = "cutoff"),
                     data.table(x = 3, value = jump, kind = "RDD jump (rate units)"),
                     data.table(value = baseline, kind = "pre-cutoff Australian rate"),
                     data.table(value = avg, kind = "sample average")), fill = TRUE),
      paste(input, "16 Jan to 23 Jun 2020", if (drop) "(first two post weeks excluded)" else "(full)"),
      ext = "png")
  }
}

balances <- list(
  c("Age", "age_balance.csv", "age_bin", "Age group", "Age_prop"),
  c("Industry", "ind_balance.csv", "industry", "Industry division", "Industry_share"),
  c("Occupation", "occ_balance.csv", "occ", "Occupation group", "Occupation_share"),
  c("Region", "region_balance.csv", "region", "Region code", "Region_share"),
  c("Incomedist", "ventile_pre_balance.csv", "ventile_pre_inc", "Prior income ventile"),
  c("Incomespouse", "ventile_spouse_pre_balance.csv", "spouse_ventile_pre_inc",
    "Partner's prior income ventile"))
for (spec in balances) {
  d <- read_input(spec[2])
  d <- d[!is.na(nz) & nz %in% 0:1 & !is.na(get(spec[3]))]
  d[, category := factor(get(spec[3]), levels = sort(unique(get(spec[3]))))]
  d[, group := ifelse(nz == 0, "Australia", "New Zealand")]
  stopifnot(!anyDuplicated(d[, .(category,group)]))
  for (field in c("result_data","matched_data")) {
    z <- d[, .(category, group, value = get(field))]
    id <- paste0(spec[1], if (field == "matched_data") "_full" else "")
    plot <- ggplot(z, aes(category,value,fill=group)) +
      geom_col(position = "dodge") + scale_fill_manual(values=colours) +
      scale_y_continuous(labels=scales::label_comma()) +
      ggplot2::labs(x=spec[4], y="People", fill=NULL,caption="Source: ABS and e61.") + theme_paper()
    plot <- label_series(plot, colours, levels(z$category)[1], max(z$value)*1.30,
                         max(z$value)*.15)
    save_chart(id, plot, z, paste(spec[2], field))
  }
  if (length(spec) == 5) {
    z <- d[, lapply(.SD,sum), by=category,
            .SDcols=c("result_data","matched_data","all_data")]
    z <- melt(z, id.vars = "category", variable.name = "group")
    z[, value := as.numeric(value)]
    z[, value := value/sum(value), by=group]
    z[, group := factor(group, labels=names(palette_samples))]
    stopifnot(all(abs(z[, sum(value), by=group]$V1 - 1) < 1e-9))
    plot <- ggplot(z, aes(category,value,fill=group)) +
      geom_col(position="dodge") + scale_fill_manual(values=palette_samples) +
      scale_y_continuous(labels=pct) + ggplot2::labs(x=spec[4],y="Share of sample",fill=NULL,
          caption="Source: ABS and e61.") +
      theme_paper()
    plot <- label_series(plot, palette_samples, levels(z$category)[1],
                         max(z$value)*1.47, max(z$value)*.15)
    save_chart(spec[5], plot, z, paste(spec[2], "pooled counts normalised within sample"),
               width=6.4)
  }
}

arr <- read_input("NZ_Arrival_dist.csv")[, .(date=as.Date(arrive_date),value=N)]
plot <- ggplot(arr, aes(date,value)) + geom_col(fill=colours[1],width=25) +
  ggplot2::labs(x="Arrival month",y="People",caption="Source: ABS and e61.") + theme_paper()
save_chart("NZ_arr_date", plot, arr, "NZ_Arrival_dist.csv")

dep <- as.data.table(read.csv(file.path(source_dir,"Arrivals_NZ.csv"),skip=6,header=FALSE,
                              fill=TRUE,col.names=c("month","n")))
dep <- dep[grepl("^[0-9]{4}M[0-9]{2}$", month)]
dep[, date := as.Date(paste0(sub("M","-",month),"-01"))]
dep[, raw := as.numeric(gsub(",", "", n, fixed = TRUE))]
stopifnot(all(is.finite(dep$raw)), !anyDuplicated(dep$date))
dep[, value := as.numeric(seasonal::final(seasonal::seas(
      ts(raw,start=c(as.integer(format(min(date),"%Y")),as.integer(format(min(date),"%m"))),
         frequency=12))))]
avg <- dep[date >= as.Date("2014-01-01") & date < as.Date("2019-10-01"),mean(value)]
dep <- dep[date >= as.Date("2018-01-01") & date < as.Date("2022-01-01"),
           .(date,value,raw,kind="seasonally adjusted monthly count")]
bands <- data.table(date=as.Date(c("2020-03-20","2020-06-20")),
                    end_date=as.Date(c("2020-06-20","2020-10-20")),kind="shaded period")
plot <- ggplot(dep,aes(date,value)) +
  annotate("rect", xmin=bands$date,xmax=bands$end_date,ymin=-Inf,ymax=Inf,
           fill=c("#66CED6","#ED7F00"),alpha=.16) +
  geom_line(colour=colours[1],linewidth=.75) +
  geom_hline(yintercept=avg,linetype="dashed",colour="grey40") +
  ggplot2::labs(x=NULL,y="Monthly arrivals in New Zealand",
    caption="Seasonally adjusted arrivals of NZ citizens from Australia.\nDashed line: Jan 2014 to Sep 2019 average. Source: Stats NZ and e61.") +
  theme_paper()
save_chart("NZ_leaving",plot,rbindlist(list(dep,bands,
  data.table(value=avg,kind="Jan 2014 to Sep 2019 average")),fill=TRUE),
  "Arrivals_NZ.csv; seasonal::seas on the supplied series")

# Structural sensitivity figures use the numerical results of the existing
# Model 16 runs. The script does not recalibrate the model.
a <- fread(file.path(model_dir,"common_cost_baseline.csv"))
b <- fread(file.path(model_dir,"common_cost_tipping_points.csv"))
left <- melt(a, id.vars=c("common_pct_wage","sep_amplitude"),
             measure.vars=c("main_find_pp","main_sep_pp"), value.name="value")
left[, outcome := ifelse(variable=="main_find_pp","Job finding","Separation")]
right <- b[mode=="recipient" & target %in% c("job_finding","separation") & result=="crossing",
           .(common_pct_wage,sep_amplitude=separation_amplitude,value=wedge_pct_wage,
             outcome=ifelse(target=="job_finding","Job finding","Separation"))]
for (z in list(left,right))
  z[, response := ifelse(sep_amplitude > .2,"Reference amplitude","Lower amplitude")]
targets <- data.table(outcome=c("Job finding","Separation"),value=c(-1.71,3.72))
make_model_plot <- function(z,y,title) {
  model_colours <- c("Job finding"="#0D8982",Separation="#ED7F00")
  p <- ggplot(z,aes(common_pct_wage,value,colour=outcome,linetype=response)) +
    geom_line(linewidth=.75) + geom_point(size=1.7) +
    scale_colour_manual(values=model_colours) +
    scale_linetype_manual(values=c("Reference amplitude"="solid","Lower amplitude"="dashed")) +
    scale_x_continuous(breaks=seq(0,30,5)) +
    scale_y_continuous(expand = expansion(mult = c(.05, .12))) +
    ggplot2::labs(x="Common work cost (% of wage)",y=y,title=title,
      caption="Solid: reference amplitude. Dashed: lower amplitude.") + theme_paper()
  span <- diff(range(z$value))
  label_series(p,model_colours,1,max(z$value)+.32*span,.15*span)
}
p1 <- make_model_plot(left,"Predicted recipient DiD (pp)","Shared work cost alone") +
  geom_hline(data=targets,aes(yintercept=value,colour=outcome),linetype="dotted",show.legend=FALSE)
p2 <- make_model_plot(right,"Additional recipient cost (% of wage)","Recipient-specific tipping points")
save_chart("model16_common_work_cost", p1+p2, rbindlist(list(
    left[,kind:="shared shock"],right[,kind:="recipient tipping point"],
    targets[,kind:="observed recipient DiD"]),fill=TRUE),
  "common_cost_baseline.csv; common_cost_tipping_points.csv",width=9.0,height=4.0)

d <- fread(file.path(model_dir,"profiles.csv"))[variant=="reference"]
z <- melt(d,id.vars=c("mode","wedge_pct_wage"),
          measure.vars=c("main_find_pp","main_sep_pp","placebo_find_pp","placebo_sep_pp"),
          value.name="value")
z[, outcome := ifelse(grepl("find",variable),"Job finding","Separation")]
z[, group := ifelse(startsWith(as.character(variable),"main"),"Recipient DiD","Placebo DiD")]
z[, panel := ifelse(mode=="NZ","NZ-specific work cost","Recipient-specific work cost")]
targets[, c("placebo","se") := .(c(-.11,-.36),c(1.32,1.00))]
targets[, c("lower","upper") := .(placebo-1.96*se,placebo+1.96*se)]
bound <- data.table(panel="NZ-specific work cost",x=c(-1,1)*100*.15/.55)
plot <- ggplot(z,aes(wedge_pct_wage,value,colour=group)) +
  geom_rect(data=targets,aes(ymin=lower,ymax=upper),xmin=-Inf,xmax=Inf,
            inherit.aes=FALSE,fill="#66CED6",alpha=.18) +
  geom_hline(data=targets,aes(yintercept=value),colour="grey30",linetype="dashed") +
  geom_vline(data=bound,aes(xintercept=x),colour="grey50",linetype="dotted") +
  geom_line(linewidth=.75) +
  facet_grid(panel~outcome,scales="free_y") +
  scale_y_continuous(expand = expansion(mult = c(.05, .12))) +
  scale_colour_manual(values=c("Recipient DiD"="#ED7F00","Placebo DiD"="#0D8982")) +
  ggplot2::labs(x="Additional work cost (% of wage)",y="Predicted DiD (pp)",
    caption="Dashed: observed recipient DiD. Shading: placebo estimate +/- 1.96 IID standard errors.") +
  theme_paper()
for (panel_name in unique(z$panel)) {
  for (outcome_name in unique(z$outcome)) {
    # facet_grid shares y ranges across the columns in each row.
    span <- diff(range(z[panel == panel_name, value]))
    plot <- label_series(plot, c("Recipient DiD"="#ED7F00","Placebo DiD"="#0D8982"),
                         -59, max(z[panel == panel_name,value])+.3*span,.15*span,
                         list(panel=panel_name,outcome=outcome_name))
  }
}
save_chart("model16_differential_profiles",plot,rbindlist(list(
  z[,kind:="model profile"],targets[,kind:="data and placebo band"],
  bound[,kind:="original NZ bound"]),fill=TRUE),
  "profiles.csv; observed contrasts and marginal IID standard errors",width=8.7,height=6)

fwrite(rbindlist(records,use.names=TRUE,fill=TRUE),file.path(root,"plot_data.csv"))
fwrite(rbindlist(catalogue),file.path(root,"figure_manifest.csv"))
message("Rendered ",length(records)," figures using theme61 ",packageVersion("theme61"))
