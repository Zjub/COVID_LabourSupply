"use strict";
// Lightweight DOM smoke test; run with Node. No browser or dependencies needed.
const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");
const vm = require("node:vm");
const read = (n) => fs.readFileSync(path.join(__dirname,n),"utf8");
const elements = Object.fromEntries(Array.from(read("index.html").matchAll(/ id="([^"]+)"/g),
  ([,id]) => [id, {clientWidth: 670,clientHeight: 280, listeners: {},
    setAttribute(){},addEventListener(name,fn){this.listeners[name]=fn;}}]));
for (const [k,value] of Object.entries({common:"20%",amplitude:"reference",mode:"recipient",
  wedge:"0",outcome:"finding",target:""})) elements[k].value=value;
const context = {document:{getElementById:(id)=>elements[id]},ResizeObserver:class{observe(){}}};
vm.runInNewContext(read("model16-data.js")+"\n"+read("dashboard.js"),context);
const set = (k,value) => {elements[k].value=value;elements[k].listeners.input();};
assert.match(elements.stats.innerHTML,/−0.07 pp/);
assert.match(elements.tips.innerHTML,/\+19.7%/);
assert.match(elements.tips.innerHTML,/\+8.0%/);
assert.match(elements.chart.innerHTML,/<path/);
assert.match(elements.levels.innerHTML,/New Zealand comparators/);
set("common","30%");
set("mode","NZ");
set("wedge","-40");
assert.match(elements.notice.textContent,/Total NZ work-cost change: −10%/);
assert.match(elements.tips.innerHTML,/−38.8%/);
set("outcome","separation");
set("target","_JK");
assert.match(elements.stats.innerHTML,/\+2.60 pp/);
elements.reference.listeners.click();
assert.equal(elements.wedge.value,"0");
assert.doesNotMatch(elements.notice.textContent,/outside/);
let count=0;
for(const a of ["lower","reference"]) for(const c of [0,5,10,15,20,25,30]) {
  set("amplitude",a); set("common",c+"%");
  for(const m of ["NZ","recipient"]) {
    set("mode",m);
    for(let w=-60;w<=60;w+=5) {
      set("wedge",String(w));
      for(const o of ["finding","separation"]) {
        set("outcome",o);
        assert.doesNotMatch(elements.stats.innerHTML+elements.chart.innerHTML,/NaN|undefined/);
        count++;
      }
    }
  }
}
console.log(`Passed manuscript spot checks and rendered ${count} scenario/outcome combinations.`);

(async () => {
  const live = (id) => elements["live-" + id];
  const panel = elements["contribution-split"];
  context.location = {protocol:"file:"};
  await vm.runInNewContext(read("live.js"),context);
  assert.match(panel.innerHTML,/<h3>Job finding<\/h3>/);
  assert.match(panel.innerHTML,/<h3>Separation<\/h3>/);
  assert.match(panel.innerHTML,/−0.17 pp/);
  assert.match(panel.innerHTML,/\+22.73 pp/);
  assert.match(elements["split-context"].textContent,/Saved default/);
  assert.match(read("index.html"),/form="live-controls"[^>]*id="live-update">Update model/);
  let offlinePrevented=false;
  live("update").listeners.click({preventDefault(){offlinePrevented=true;}});
  assert.equal(offlinePrevented,true);
  assert.match(live("status").textContent,/Julia is not connected/);

  let payload;
  for (const [k,v] of Object.entries({common:10,recipient:5,nz:0,supplement:28})) {
    live(k).reportValidity=live(k).checkValidity=()=>true;
    live(k).valueAsNumber=v;
  }
  for (const [k,v] of Object.entries({amplitude:"reference",anchor:"20%",method:"fixed"})) {
    live(k).reportValidity=live(k).checkValidity=()=>true;
    live(k).value=v;
  }
  context.location.protocol="http:";
  const contribution={work:-.5,supplement:-1,background:.1,total:-1.4,off:-.4,common:-.2,differential:-.3};
  context.fetch=async (url, options) => {
    if (url.endsWith("/status")) return {ok:true,json:async()=>({ready:true})};
    payload=JSON.parse(options.body);
    const flows={finding:contribution,separation:contribution};
    return {ok:true,json:async()=>({recipient:flows,placebo:flows,loss:1,converged:true,
      mu_pre:.05,mu_post:.04,common_sep:.006,bound:false})};
  };
  await vm.runInNewContext(read("live.js"),context);
  assert.equal(panel.hidden,false);
  assert.equal(live("launch").hidden,true);
  assert.match(panel.innerHTML,/−1.40 pp/);
  assert.match(elements["split-context"].textContent,/common 10%/);
  assert.equal(payload.method,"fixed");
  live("recipient").valueAsNumber=7;
  live("recipient").listeners.input();
  assert.equal(panel.hidden,true);
  assert.match(live("status").textContent,/Unapplied changes/);
  let prevented=false;
  const update=()=>live("controls").listeners.submit({preventDefault(){prevented=true;}});
  await update();
  assert.equal(prevented,true);
  assert.equal(payload.recipient,7);
  assert.equal(payload.method,"fixed");
  assert.equal(live("status").textContent,"Model up to date.");
  live("method").value="refit";
  live("method").listeners.input();
  await update();
  assert.equal(payload.method,"refit");
  assert.equal(panel.hidden,false);
  console.log("Passed contribution-split checks for offline defaults, live updates and stale results.");
})().catch((error)=>{console.error(error);process.exitCode=1;});
