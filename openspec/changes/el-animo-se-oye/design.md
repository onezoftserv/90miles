## Decisions

1. **Placed, not global.** The wildlife kind already had a sound field, played at full level wherever the animal stood. It now goes through `WorldSounds`, with the same hearing distance and side as a creature's cue, so animals across the island do not alarm anybody.
2. **One sound a flock.** The bank's shortest repeat (1.5 s for the wings) is longer than the flock's spread of reaction times (0.35 s).
3. **One cue an action.** A drink that also cheers plays "used", which already says it worked; the rising notes are for Ánimo alone.
4. **A slow fall is heard at the tier, not on the way.** Night and solitude take Ánimo in small steps; a sound a step would nag. Climbing back into a tier slowly is silent: the colour returning shows it.
5. **The body on show.** The cue follows the meters the HUD shows, like the hurt cues. The first tier seen only seeds.

## Reference games

- **Shattered Pixel Dungeon** (`Assets.Sounds`, `DEGRADE` and `DEBUFF` played from `Warlock.java` and `Shaman.java` when the hero is weakened). *Borrowed*: a short sound of its own for a weakening that is not a wound. *Rejected*: playing it from the thing that caused it; here the meter is watched, so every cause is covered.
- **Brogue CE**: no audio.
- **DCSS**: `sound.cc` ties sounds to message patterns; not used, our cues are tied to state.
- **Don't Starve Together** (`docs/REFERENCE_DST.md`, "Birds landing and scattering", "Insanity tiers"). *Borrowed*: birds going up as news, and sanity heard as well as seen. *Rejected*: constant whispers at low sanity, which would sit on top of the danger music.
