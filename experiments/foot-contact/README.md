# Foot contact

**Question.** Why do two characters moving at the same speed feel different?

Open [index.html](index.html) in a browser. Everything runs locally. Pause
and drag the stance slider. The dashed mark is the foot's initial position.
In the upper example the ankle moves back by a fixed 20 pixels relative
to the hip. In the lower example the foot stays at the mark.

| Body travel | Upper foot drift | Lower foot drift |
| --- | --- | --- |
| 20 px | 0 px | 0 px |
| 32 px | +12 px | 0 px |
| 48 px | +28 px | 0 px |

These are expected horizontal displacements at full stance. Run
`node check.js` here to test the same equations used by the browser.
The study isolates one support leg. It resets after stance and does
not simulate a full walking cycle.

**Next test.** Add the opposite leg and check the transfer of weight.
See [character motion](../../docs/game-development/character-motion.md).
