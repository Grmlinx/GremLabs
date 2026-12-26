# Character motion in a small living scene

A long idle loop can still feel stiff. Give the actor something to notice,
a reason to move and a consequence the audience can see.

## Techniques from games

Thomas Vasseur describes [the Dead Cells art pipeline](https://www.gamedeveloper.com/production/art-design-deep-dive-using-a-3d-pipeline-for-2d-animation-in-i-dead-cells-i-).
The team posed a 3D skeleton and exported sprites and normal maps. A reusable
rig made it practical to change timing while preserving the character's shape.
A 2D study can borrow that separation of pose and rendering.

In [the Owlboy interview](https://www.gamedeveloper.com/art/using-graphics-to-express-character-and-theme-in-i-owlboy-i-),
the team explains how gestures convey personality without dialogue. Let a
careful character pause to inspect an object while an impatient companion
leans forward. Test whether the difference reads in silhouette.

## Planted feet

A prototype moved the body 32 pixels during a stance while the paw moved
only 20 pixels back. The remaining 12 pixels looked like skating. Use a
common motion clock. Hold the contact point in world coordinates while
the knee bends. Ease the airborne return and preserve the planted foot
during a turn. Try the [interactive comparison](../../experiments/foot-contact/README.md).

## A handoff to test

1. Turn the eyes first, shift the hips, then bend the knees. Keep a clear gap
   between the hand and the face so the pose reads at thumbnail size.
2. Anchor the prop to the wrist. Use the same coordinates for its light and shadow.
3. Have a bird hop closer, pause and tilt its head. Transfer the prop from the
   hand to the beak at a shared contact frame. Let the bird react before the
   environment lights up.
4. Scrub contact in both directions. A bright glow can hide a gap, so repeat
   with glow disabled. Check that fingers, feet and the prop stay attached.

### Raven handoff study

In a local animation test, placing a spark at a fixed offset in world space
missed a moving beak by 8–13 pixels. Mark the bill tip in the sprite's own
coordinates. Transform that point into the scene using the same head pivot,
rotation, facing direction and hop as the raven. Anchor the spark there from
contact until release. Check both directions of travel with the glow off.

Give each boot a separate ankle joint so the sole stays flat while the shin
tilts into a kneel. Keep the raven's shadow on the floor as its body and wings
rise. Review takeoff, peak and landing against one fixed floor mark.

The measured gap comes from this study. The game interviews above inform the
approach to posing and gesture. The pixel count depends on sprite scale.

## Depth and visibility

- Draw far limbs, legs, coat, head and near arm in order. Check joint pivots
  against the actual sprite artwork. Reserve the strongest contrast for
  faces, hands and tools. Inspect the result at final pixel size.
- A train crossed a foreground post and boats crossed masonry. Mask the nearer
  structures and check entry, midpoint and exit. Fade a carried lamp together
  with its owner.
- Turning texture coordinates can reverse visible motion. A bird dipped while
  a light passed overhead. Test gaze against a fixed target before animating it.

## Responsive scenes

Use a local simulated feed and fixed time. If placement is random, record
a seed and replay it. Try populated, missing, stale, alert, recovery and a
second alert soon after recovery. Confirm that absent measurements render
as unknown and a missing sample cannot invent an incident. Keep fixtures
out of releases.

A motion counter can find a frozen region. It cannot establish intent,
readability or correct overlap. Inspect a complete loop at normal speed
and ask an independent viewer what happened before revealing the brief.
