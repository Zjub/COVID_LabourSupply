"use strict";
function renderContributionSplit(recipient, description) {
  const split = document.getElementById("contribution-split");
  const context = document.getElementById("split-context");
  const fmtPP = (x) => signed(x) + " pp";
  const rows = [["work","Work costs"],["supplement","Supplement"],["background","Other shared shocks"]];
  const scale = Math.max(1,...Object.values(recipient).flatMap((v) => rows.map(([k]) => Math.abs(v[k]))));
  split.innerHTML = Object.entries(recipient).map(([outcome, values]) =>
    `<article class="split-card">
    <h3>${title[outcome]}</h3>
    <dl>${rows.map(([key,label]) => {
      const n = values[key], length = 50 * Math.abs(n) / scale;
      return `<div class="split-row ${key}"><dt>${label}</dt><dd>${fmtPP(n)}</dd>
        <dd class="split-track" aria-hidden="true"><span style="--start:${n < 0 ? 50-length : 50}%;--length:${length}%"></span></dd></div>`;
    }).join("")}</dl>
    <p class="split-total"><span>Predicted recipient DiD</span><strong>${fmtPP(values.total)}</strong></p>
    <small class="split-observed">Empirical recipient DiD: ${fmtPP(empirical[outcome].main)}</small>
    </article>`).join("");
  context.textContent = description;
}

(async function connectLiveModel() {
  const el = (id) => document.getElementById("live-" + id);
  const split = document.getElementById("contribution-split");
  const context = document.getElementById("split-context");
  const status = (msg) => { el("status").textContent = msg; };
  let connected = false;
  el("update").addEventListener("click", (event) => {
    if (connected) return;
    event.preventDefault();
    status("Julia is not connected. Start the live dashboard using the instructions below.");
  });
  const fmtPP = (x) => signed(x) + " pp";
  // Snapshot from solve_live.jl at the documented default; works via file://.
  renderContributionSplit({
    finding:{work:-0.16765269241857672,supplement:-2.4036103594755374,background:0.09694714353175593,total:-2.474315908362358},
    separation:{work:1.253527742212897,supplement:22.734389331076255,background:-0.0005692443969619598,total:23.98734782889219}
  }, "Saved default · 20% common work cost · no group offsets · 28% Supplement increase (all as shares of wages). Launch the local server to update the split.");
  if (location.protocol !== "http:") return;
  const assumptionKeys = ["common","recipient","nz","supplement","amplitude","anchor","method"];
  const get = (report = true) => {
    for (const key of assumptionKeys) {
      const input = el(key);
      if (!(report ? input.reportValidity() : input.checkValidity())) return null;
    }
    return Object.fromEntries(assumptionKeys.map((key) => [key,
      key === "amplitude" || key === "method" ? el(key).value :
      key === "anchor" ? parseInt(el(key).value,10) : el(key).valueAsNumber]));
  };
  const buttons = ["update","apply","copy"];
  let busy = false;
  let last = "";
  function show(result, a, method) {
    const {finding, separation} = result.recipient;
    renderContributionSplit(result.recipient, `Live run · work costs: common ${a.common}%, recipient offset ${a.recipient}%, NZ offset ${a.nz}% · Supplement increase: ${a.supplement}% of wages.`);
    el("scenario").textContent = `Run: ${method === "refit" ? "refit, then hold parameters fixed" : "fixed saved parameters"} · ${a.amplitude} separation response · ${a.anchor}% calibration anchor. Work costs: common ${a.common}%, recipient offset ${a.recipient}%, NZ offset ${a.nz}%. Supplement: +${a.supplement}% of wages.`;
    el("placebo").textContent = `Predicted placebo DiD: ${fmtPP(result.placebo.finding.total)} for job finding; ${fmtPP(result.placebo.separation.total)} for separation. Supplement off, the recipient DiDs are ${fmtPP(finding.off)} and ${fmtPP(separation.off)}, respectively.`;
    el("split").textContent = `Common work cost alone contributes ${fmtPP(finding.common)} to job finding and ${fmtPP(separation.common)} to separation. Adding the selected group offsets contributes a further ${fmtPP(finding.differential)} and ${fmtPP(separation.differential)}, respectively.`;
    el("fit").textContent = `Untreated-moment loss with Supplement off: ${fmt(result.loss,3)}. ${method === "refit" ? "Live refit" : "Saved anchor"} convergence: ${result.converged ? "yes" : "no"}; near a fit bound: ${result.bound ? "yes" : "no"}. Matching efficiency (pre → post): ${fmt(result.mu_pre,5)} → ${fmt(result.mu_post,5)}; background separation hazard increase: ${fmt(result.common_sep*100,3)} pp. Both recipient post-period DiDs are held out of the refit.`;
    el("results").hidden = false;
  }
  async function run() {
    if (busy) return;
    const a = get();
    if (!a) return;
    const {method} = a;
    busy = true;
    last = "";
    el("results").hidden = true;
    split.hidden = true;
    context.hidden = true;
    buttons.forEach((id) => { el(id).disabled = true; });
    el("update").textContent = "Updating model…";
    status(method === "refit" ? "Refitting in Julia, holding out both recipient DiDs…" : "Running counterfactuals in Julia…");
    try {
      const response = await fetch("/api/solve", {method:"POST", headers:{"Content-Type":"application/json"},
        body:JSON.stringify(a)});
      const result = await response.json();
      if (!response.ok) throw Error(result.error || "Solver request failed.");
      last = JSON.stringify(a);
      const current = get(false);
      if (!current || JSON.stringify(current) !== last) {
        status("Assumptions changed during the run. Select Update model to apply them.");
        return;
      }
      show(result,a,method);
      split.hidden = false;
      context.hidden = false;
      status(result.converged ? "Model up to date." : "Model updated. Caution: the calibration did not report convergence.");
    } catch (error) {
      status(`No live result: ${error.message}`);
    } finally {
      busy = false;
      buttons.forEach((id) => { el(id).disabled = false; });
      el("update").textContent = "Update model";
    }
  }
  try {
    const response = await fetch("/api/status");
    if (!response.ok || !(await response.json()).ready) throw Error("Model not ready.");
  } catch {
    status("This page is not connected to Julia. Open the live dashboard to apply changes.");
    return;
  }
  connected = true;
  el("launch").hidden = true;
  el("controls").hidden = false;
  el("controls").addEventListener("submit", (event) => { event.preventDefault(); return run(); });
  function changed() {
    el("results").hidden = true;
    split.hidden = true;
    context.hidden = true;
    status("Unapplied changes. Select Update model to refresh the contribution split.");
  }
  assumptionKeys.forEach((key) => el(key).addEventListener("input",changed));
  el("copy").addEventListener("click",() => {
    el("common").value = parseInt(controls.common.value,10);
    el("recipient").value = controls.mode.value === "recipient" ? controls.wedge.value : 0;
    el("nz").value = controls.mode.value === "NZ" ? controls.wedge.value : 0;
    el("amplitude").value = controls.amplitude.value;
    el("anchor").value = controls.common.value;
    changed();
  });
  await run();
})();
