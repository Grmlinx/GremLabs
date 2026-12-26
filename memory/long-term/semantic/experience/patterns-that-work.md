# Patterns that work

## Review motion twice

A changed-pixel check detected activity even where a boat moved across a
solid pier. Review one full-speed pass for the intended action, then scrub
only the contact and overlap frames. Record why the automated check missed
the defect. See [depth and visibility](../../../../docs/game-development/character-motion.md#depth-and-visibility).

## Keep measurements separate from illustration

A softer sampling filter helped diagonal edges but small numbers needed
precise strokes. Use separate sampling for art and type, then check both
with a known fixture at the final display size.

## Check a held prop at the turn

At a reversal, inspect the wrist angle, palm overlap and tip path separately.
A valid elbow can still leave a shaft drawn through the fingers. See
[the grip study](../../../../docs/game-development/character-motion.md#a-grip-that-survives-a-turn).

## Separate the rig from the outline

When a tiny articulated shape looks striped, preserve its moving joints and
test a single outside edge. Compare at the final pixel size against both
bright and dark backgrounds. See [the hand study](../../../../docs/game-development/character-motion.md#detail-at-ten-pixels).

## Trace a misplaced contact back to its drawing layer

Before adjusting the camera, check whether the layer even receives camera
motion. Compare seat, hand and table in one coordinate space. See the
[café study](../../../../docs/game-development/character-motion.md#seat-the-character-before-animating-the-exchange).

## Check the middle of a turn

For a rigid object, interpolate direction as an angle and reconstruct the
offset at fixed radius. See [the rose](../../../../docs/game-development/character-motion.md#keep-the-stem-rigid).
