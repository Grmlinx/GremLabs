# Night Watch

Can a person and a raven communicate without dialogue while a city keeps moving?

## Run locally

Use Godot 4.6 with a graphical display. From this folder, run the following.

```sh
godot --audio-driver Dummy --script display.gd -- . 0
```

The dot supplies a local input directory. The final zero selects normal
playback. This checkout has no live feed. Leave the directory free of
measurement files to watch the artwork with the indicator hidden. Close the
window to stop. The separate development capture mode expects private test
inputs and is outside this portable study.

## What to watch

Follow the hand, the beak and the spark as one exchange. Then watch the
ground around the feet. The original fixed-offset spark visibly missed a
moving beak. See [the contact study](../../docs/game-development/character-motion.md#raven-handoff-study)
and [the design choice](../../governance/decisions/0002-contact-and-rendering.md).
On a second viewing, check where passing traffic disappears behind near objects.

## Working files

- [display.gd](display.gd) sets the scene clock, joint transforms and input handling.
- [rain.gdshader](rain.gdshader) draws the layers, lighting, movement and optional indicator.
- The PNG files are generated original artwork with provenance metadata.
  Raw files are procedural RGBA8 art layers. Their dimensions are in the loader.
- [bundle.py](bundle.py) is an optional Python helper. Running `python bundle.py .`
  creates a local runtime archive and prints its digest. It omits the Godot
  project file and expects a preconfigured runtime. Use this source folder
  for standalone playback.

The next test is to mute the glow and ask a viewer who initiated the exchange.
A successful launch alone cannot answer that question.
