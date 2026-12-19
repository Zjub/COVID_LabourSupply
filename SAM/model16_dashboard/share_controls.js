"use strict";
const supplementChoice = byId("share-supplement");
function updateShare() {
  const common = parseInt(controls.common.value,10);
  const mode = controls.mode.value;
  const offset = Number(controls.wedge.value);
  const bump = Number(supplementChoice.value);
  const amp = controls.amplitude.value;
  const key = [amp,common,mode,offset,bump].join(":");
  const description = `Saved Model 16 scenario · ${amp} separation response · common work cost ${common}% of wages · ${mode === "NZ" ? "NZ" : "recipient"} offset ${signed(offset,0)}% · Supplement +${bump}%.`;
  const found = SHARE[key];
  if (!found) {
    byId("contribution-split").textContent = "";
    byId("split-context").textContent = "No precomputed result for this combination.";
    return;
  }
  renderContributionSplit(found,description);
}
for (const key of ["common","mode","wedge","amplitude"]) {
  controls[key].addEventListener("input",updateShare);
}
supplementChoice.addEventListener("input",updateShare);
byId("reference").addEventListener("click",updateShare);
updateShare();
