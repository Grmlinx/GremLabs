# 0002 • Separate contact from appearance

Adopted for the character studies on 2026-12-26.

A smooth-looking loop still produced sliding feet and a visible gap during
an exchange. Extra animation frames did not define where contact should occur.

Set joint and prop anchors in the actor's coordinate system. Derive the
bill tip from the head transform, plant the support foot in world space and
keep the shadow on the floor. Apply the art treatment after solving contact.
When a scene carries measurements, sample the type separately from the art.

The extra anchors require checking after a sprite change. Revisit if a
different camera or perspective changes which coordinate system owns the
contact. The [character note](../../docs/game-development/character-motion.md)
records the observations. [Foot contact](../../experiments/foot-contact/README.md)
isolates one part of this decision.
