# From sliding feet to a shared contact point

A stride mismatch led to a [small comparison](../../../../experiments/foot-contact/README.md).
A later handoff exposed the same kind of problem in a moving head. Both
contacts depended on knowing which object owned the movement. This informed
[decision 0002](../../../../governance/decisions/0002-contact-and-rendering.md).

The earlier ambient scene also exposed a separate limitation of numerical
motion checks. A moving object could cross a foreground structure and still
pass. That finding led to the [motion review](../../procedural/review-motion.md).

After the baseline, split the hand from the sleeve, revised walking and
landing, and added a [pose regression check](../../../../governance/audit/2026-12-26-motion.md).

Added staggered finger motion, a shared outline and a transparent cabin
window. Recorded [pose and package checks](../../../../governance/audit/2026-12-26-fingers.md).

Replaced the cabin composition with one side-on booth. Added a rose transfer
and extended [leg checks](../../../../governance/audit/2026-12-26-cafe.md) to sitting.
