# Design

## Context

At night `NightDarkness` lays a dark sheet over the island with holes at this peer's sight, the fires and every `LightSpot`. A `LightSpot` is also a rule: patrols see who stands in it and crabs keep off it. The run already knows when the lighthouse's lamp burns: `EstrechoTuning.lit_by(run_record)`, from the flags `caridad_lamp` and `faro_prendido`, which every peer holds.

## Decisions

- **D1 A lit window is not a `LightSpot`.** `WindowLights` is a child of the house's scene and puts itself in the group `night_glints`; `NightDarkness` adds what its members answer after the real lights and before the sea's glints, so its cap of 24 drops a glint before a fire. Nothing else reads the group.
- **D2 The glass is found in the house's own picture.** The scene names the panes; only the pixels of the building's dark glass in them are lit. The fisherman's house changes its picture with the raft in its living room, and what is drawn before a window stays before it.
- **D3 The pool is deep orange and weak.** A yellow one burnt Caridad's white wall out to a disc.
- **D4 Who is home is said by the scene, not by a rule.** The house of the dark lighthouse is its own scene with no windows lit, picked through `ShelterArtData`'s `<chain>:<variant>` entry (`el-hotel`). The resort's shell has none either.
- **D5 The tower is a decor piece with a scene.** `DecorLook.scene` lets an upright piece be more than a picture; `DecorView` stands it as before and tells it its island, and it picks the abandoned picture on the variant `apagado`. The island hands it the session, and it follows the flags itself, so a client and a player who joins late see the lamp with nothing sent.
- **D6 The beams are seen from above and in front**: they turn in a circle squashed to half its height, 14 s a turn, three wedges each, the narrowest the longest. They are drawn on their own layer over the night's sheet and under the HUD, as the lightning is. Each peer turns them on its own clock; two players may see them a few degrees apart, which nothing depends on.
- **D7 Two back-to-back beams**, not one: with one, a player who looks for a few seconds sees none.

## Rejected

- Making the beam a `LightSpot` that sweeps: it would show the player to the dawn patrol on the island where the lamp is the reward.
- Lighting the windows by who is inside: people's places are the simulation's, and the one case that matters, the empty house, is a variant.

## Reference games

The clones in `reference/` are not on the machine this was built on, and no page was looked up: these are from memory and only place the idea.

- **Shattered Pixel Dungeon** and **Brogue CE** draw light sources that matter to the player's sight; neither has light that is only scenery. Rejected here on purpose (D1): the island's rules of light are already told by fires and lamps, and a window must not promise shelter from them.
- **DCSS**: nothing comparable.
- **Don't Starve Together**: villages whose windows glow at dusk tell from afar that somebody lives there. The idea, in our own words and with our own houses.
