const assert = require("node:assert/strict");
const contact = require("./contact.js");
for (let travel = 12; travel <= 48; travel++) {
  for (let i = 0; i <= 100; i++) {
    for (const planted of [true, false]) {
      const phase = i / 100;
      const p = contact(travel, phase, planted);
      const expected = planted ? 0 : (travel - 20) * phase;
      assert(Math.abs(p.drift - expected) < 1e-8);
      assert(Math.abs(Math.hypot(p.hip - p.kneeX, 54 - p.kneeY) - 44) < 1e-8);
      assert(Math.abs(Math.hypot(p.ankle - p.kneeX, 127 - p.kneeY) - 44) < 1e-8);
    }
  }
}
console.log("Passed 7,474 poses for drift and both leg lengths.");
