"use strict";
const byId = (id) => document.getElementById(id);
const controls = Object.fromEntries(
  ["common", "amplitude", "mode", "wedge", "outcome", "target"].map((id) => [id, byId(id)])
);
const fmt = (n, digits = 2) =>
  (Math.abs(n) < 0.5 * 10 ** -digits ? 0 : n).toFixed(digits).replace("-", "−");
const signed = (n, digits = 2) => (n >= 0.5 * 10 ** -digits ? "+" : "") + fmt(n, digits);
const empirical = {finding: {main: -1.71, p: -.11, se: 1.32}, separation: {main: 3.72, p: -.36, se: 1.00}};
const groups = ["Australian recipients", "Australian non-recipients", "New Zealand comparators"];
const title = {finding: "Job finding", separation: "Separation"};
const draw = (series, point, outcome, target, common, nz) => {
  const chart = byId("chart");
  const w = Math.max(245, chart.clientWidth);
  const h = chart.clientHeight || 280;
  const l = 42, r = w - 15, t = 20, b = h - 52;
  const [low, high] = [empirical[outcome].p - 1.96 * empirical[outcome].se,
    empirical[outcome].p + 1.96 * empirical[outcome].se];
  const vals = [0, target, low, high, ...series.flatMap((row) =>
    [row.outcomes[outcome].main, row.outcomes[outcome].placebo])];
  const span = Math.max(...vals) - Math.min(...vals);
  const ymin = Math.min(...vals) - span * .10, ymax = Math.max(...vals) + span * .12;
  const x = (v) => l + (v + 60) / 120 * (r - l);
  const y = (v) => b - (v - ymin) / (ymax - ymin) * (b - t);
  const line = (x1,y1,x2,y2,col,dash="",width=1) =>
    `<line x1="${x1}" y1="${y1}" x2="${x2}" y2="${y2}" stroke="${col}" stroke-width="${width}" stroke-dasharray="${dash}"/>`;
  const label = (x1,y1,v,anchor="middle",colour="#476268") =>
    `<text x="${x1}" y="${y1}" fill="${colour}" font-size="12" text-anchor="${anchor}">${v}</text>`;
  const path = (k,col,dash="") => {
    const d = series.map((v,i) => `${i ? "L" : "M"}${x(v.wedge)},${y(v.outcomes[outcome][k])}`).join(" ");
    return `<path d="${d}" fill="none" stroke="${col}" stroke-width="2.4" stroke-dasharray="${dash}"/>`;
  };
  chart.setAttribute("viewBox", `0 0 ${w} ${h}`);
  chart.setAttribute("aria-label", `${title[outcome]} DiD profiles in percentage points; current additional work cost ${point.wedge}% of weekly wages.`);
  const step0 = (ymax-ymin) / 5;
  const scale = 10 ** Math.floor(Math.log10(step0));
  const step = ([1, 2, 2.5, 5, 10].find((n) => n * scale >= step0) ?? 10) * scale;
  let html = "";
  for(let v=Math.ceil(ymin/step)*step; v<=ymax; v+=step) {
    html += line(l,y(v),r,y(v),"#dae5e4") + label(l-6,y(v)+4,fmt(v, step < 1 ? 1 : step % 1 ? 1 : 0),"end");
  }
  html += `<rect x="${l}" y="${y(high)}" width="${r-l}" height="${y(low)-y(high)}" fill="#087c75" opacity=".09"/>`;
  if (nz) html += line(x(-common),t,x(-common),b,"#77928f","2 5");
  html += line(l,y(target),r,y(target),"#424c4e","7 4") + line(l,b,r,b,"#77928f");
  html += path("main","#a54b06") + path("placebo","#087c75","2 4");
  html += line(x(point.wedge),t,x(point.wedge),b,"#52686a","3 4");
  for(const [key,col] of [["main","#a54b06"],["placebo","#087c75"]]) {
    html += `<circle cx="${x(point.wedge)}" cy="${y(point.outcomes[outcome][key])}" r="4" fill="${col}" stroke="white" />`;
  }
  const tick = w < 430 ? [-60,0,60] : [-60,-40,-20,0,20,40,60];
  for (const v of tick) html += label(x(v),b+18,fmt(v,0));
  html += label((l+r)/2,b+39,"Additional work cost (% of wage)");
  html += label(l-6,12,"pp","end");
  chart.innerHTML = html;
};

function render() {
  const common = parseInt(controls.common.value,10), mode = controls.mode.value;
  const outcome = controls.outcome.value, jk = controls.target.value;
  const data = MODEL16[`${controls.amplitude.value}:${common}`];
  const series = data.profiles[mode], wedge = Number(controls.wedge.value);
  const point = series.find((row) => row.wedge === wedge);
  if (!point) throw Error(`Missing evaluated grid point: ${common}, ${mode}, ${wedge}`);
  const target = outcome === "separation" && jk ? 2.60 : empirical[outcome].main;
  const value = point.outcomes[outcome];
  byId("wedge-number").value = signed(wedge,0) + "% of wage";
  controls.wedge.setAttribute("aria-valuetext", signed(wedge,0) + "% of weekly wage");
  byId("stats").innerHTML = [
    ["Recipient DiD",value.main,"main"], ["Placebo DiD",value.placebo,"placebo"], ["Empirical recipient DiD",target,""]
  ].map(([name,n,cls]) => `<div class="${cls}"><small>${name}</small><strong>${signed(n)} pp</strong></div>`).join("");
  draw(series,point,outcome,target,common,mode === "NZ");
  byId("placebo-note").textContent = "Orange solid: recipient. Teal dotted: placebo. Shading: empirical placebo ± 1.96 IID standard errors (descriptive only)." +
    (mode === "NZ" ? " The faint vertical line marks zero total NZ work-cost change." : "");
  const total = common + wedge;
  const notices = [];
  if (mode === "NZ") {
    notices.push(`Total NZ work-cost change: ${signed(total,0)}% of wages.`);
    if (total < 0) notices.push("Work becomes less costly for the NZ group despite the common pandemic shock.");
    if (Math.abs(wedge) > 27.27) notices.push("The offset is outside the original NZ calibration bound (±27.27%).");
  }
  byId("notice").hidden = !notices.length;
  byId("notice").textContent = notices.join(" ");
  const tip = data.tipping[mode];
  const crossing = (row) => row.wedge === null ? "No crossing on grid"
    : `<strong>${signed(row.wedge,1)}% of wages</strong>` +
      (mode === "NZ" ? `<small>Net NZ cost: ${signed(common + row.wedge,1)}%</small>` : "");
  const best = tip["joint" + jk];
  byId("tips").innerHTML = `<p><small>Match job finding</small><br>${crossing(tip.job_finding)}</p>
    <p><small>Match separation</small><br>${crossing(tip["separation" + jk])}</p>
    <p><small>Closest joint point</small><strong>${signed(best.wedge,1)}% of wages</strong>
    <small>${signed(best.finding)} pp job finding; ${signed(best.separation)} pp separation</small></p>`;
  byId("levels").innerHTML = value.levels.map(([pre,post],i) =>
    `<tr><th scope="row">${groups[i]}</th><td>${fmt(pre)}%</td><td>${fmt(post)}%</td><td>${signed(post-pre)} pp</td></tr>`).join("");
  const base = data.baseline.outcomes[outcome].main, effect = data.policy[outcome];
  byId("policy").textContent = `At zero differential and the selected common cost: Supplement off gives a recipient DiD of ${signed(base)} pp. Switching it on at the same fitted parameters changes that DiD by ${signed(effect)} pp, giving ${signed(base+effect)} pp. This is a separate, zero-differential benchmark; the selected sensitivity run still has the Supplement off.`;
  byId("fit").textContent = `Training loss: ${fmt(point.loss,3)}; converged: ${point.converged ? "yes" : "no"}; near a fitting bound: ${point.bound ? "yes" : "no"}. Separation amplitude: ${fmt(data.amplitude,3)}. For each common cost the shared inputs are refitted to pre-period and untreated moments. The NZ-only profile also refits at each offset; the recipient-only profile leaves those inputs unchanged because recipient post-period outcomes are held out.`;
}
Object.values(controls).forEach((el) => el.addEventListener("input",render));
byId("reference").addEventListener("click",() => { controls.wedge.value = "0"; render(); });
render();
new ResizeObserver(render).observe(byId("chart"));
