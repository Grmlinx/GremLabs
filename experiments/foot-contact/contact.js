function contact(travel, phase, planted) {
  const hip = 94 + travel * phase;
  const ankle = hip + 18 - (planted ? travel : 20) * phase;
  const dx = ankle - hip;
  const dy = 73;
  const distance = Math.hypot(dx, dy);
  const offset = Math.sqrt(44 ** 2 - distance ** 2 / 4);
  return {
    hip, ankle, drift: ankle - 112,
    kneeX: (hip + ankle) / 2 + offset * dy / distance,
    kneeY: 54 + dy / 2 - offset * dx / distance
  };
}
if (typeof module !== "undefined") module.exports = contact;
