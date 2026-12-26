# 0003 • Give the grip its own joint

Adopted for Night Watch on 2026-12-26. Extends [decision 0002](0002-contact-and-rendering.md).

The hands were the most distracting part of a stiff pose. Treating the sleeve,
wrist and fingers as a single textured limb tied the angle of a grip to the
forearm. A wand could appear painted across the palm, and lifting a lantern
could rotate the entire sleeve.

Solve the elbow with a bounded reach. Give the wrist limited flex, draw the
hand separately under the cuff and leave the palm visible at the prop anchor.
Keep the wand length fixed through its arc. Preserve a separate anchor for
the beak, scaled with the bird.

Each new costume now needs a wrist pivot and a tested texture boundary.
Revisit those two values if the hand changes size or if the cuff obscures
the fingers. Review the [motion checks](../audit/2026-12-26-motion.md)
and inspect the visible grip at the turn of each gesture.
