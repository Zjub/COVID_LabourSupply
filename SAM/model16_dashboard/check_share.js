"use strict";
const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");
const vm = require("node:vm");
const html = fs.readFileSync(path.join(__dirname,"Model 16 - coauthor dashboard.html"),"utf8");
assert.doesNotMatch(html,/<script\s+src=|\/api\/|127\.0\.0\.1/);
const elements = Object.fromEntries(Array.from(html.matchAll(/ id="([^"]+)"/g), ([,id]) =>
  [id, {clientWidth:640,clientHeight:280,events:{},setAttribute(){},addEventListener(name, fn){
    (this.events[name] ??= []).push(fn);
  }}]));
for (const [k,v] of Object.entries({common:"20%",amplitude:"reference",mode:"recipient",
  wedge:"0",outcome:"finding",target:"","share-supplement":"28"})) elements[k].value=v;
const context = vm.createContext({document:{getElementById:(id)=>elements[id]},
  ResizeObserver:class{observe(){}}, fetch(){throw Error("Unexpected network request");}});
for (const [,js] of html.matchAll(/<script>([\s\S]*?)<\/script>/g)) vm.runInContext(js,context);
const result = elements["contribution-split"];
const set = (k,v) => {
  elements[k].value=v;
  for (const fn of elements[k].events.input) fn();
};
assert.match(result.innerHTML,/−2.40 pp/);
assert.match(result.innerHTML,/\+22.73 pp/);
set("share-supplement","0");
assert.match(result.innerHTML,/Supplement<\/dt><dd>0.00 pp/);
for (const amp of ["lower","reference"]) for (const c of [0,5,10,15,20,25,30])
  for (const group of ["NZ","recipient"]) for(let offset=-60;offset<=60;offset+=5)
    for (const bump of [0,14,28]) {
      // Assign together, then dispatch a real input handler to refresh the display.
      elements.amplitude.value=amp;
      elements.common.value=c+"%";
      elements.mode.value=group;
      elements.wedge.value=String(offset);
      set("share-supplement",String(bump));
      assert.match(result.innerHTML,/Predicted recipient DiD/);
      assert.doesNotMatch(result.innerHTML,/NaN|undefined/);
    }
console.log("Verified 2,100 embedded scenario displays and no network dependency.");
