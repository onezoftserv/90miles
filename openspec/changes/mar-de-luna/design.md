# Design: mar-de-luna

## Shape

- `NightDarkness._process` asks `ridden(body)`: the crossing under way whose riders include this peer's player (`Crossing.ridden_by(session, peer)`: not finished, with a plan, `peers()` has the peer). Every peer can answer it: `Crossing.launch` runs on every peer with the riders, and a client's crossing gets its plan from the host (`receive_plan`) or from the snapshot on a rejoin.
- `target_darkness(at_sea)`: 0 outside the dark phases; `sea_darkness` for a rider, `darkness` otherwise. The fade rate is unchanged (`darkness / fade_s`), so the sea's night comes on in about 3.4 s.
- `world_lights(body, crossing)`: own sight (`sea_night_sight_tiles` at sea), each lit fire, each lit light, then `sea_glints(crossing)`:
  - every lane beat that is shown and on the sea (`beat_shown`, `beat_on_sea`): its centre, radius half its width plus `glint_tiles`, so a beat the party took (`taken`) stops glinting;
  - `CrossingCutterLook.glints(step)`: the hull's middle (radius half its diagonal), then points down the beam's lane from the hull's bottom to the sea's bottom every `step` tiles, radius the beam's half width plus half a tile. Empty while the cutter is not on the sea;
  - `FalseShoreView.glints(extra)`: the true lights' middle while shown, the false lights' middle while this peer's player believes them, radius half their span plus `glint_tiles`.
- `screen_lights(lights, to_screen, view)`: maps to screen pixels, drops a light whose pool cannot reach the view, and stops at `MAX_LIGHTS` (24, the shader's array). The order puts glints last, so the cap drops a glint before a lamp.

## Reference games

`reference/` cloned. Ideas only.

- **Shattered Pixel Dungeon** (`levels/Level.java`: `viewDistance` is 8, cut to 5/8 on a level with the DARK feeling and to 2 under the Darkness challenge). Borrowed: darkness shortens sight by a measured share and leaves room to act; the sea's night is the "dark feeling" level, not the challenge.
- **Brogue CE** (`src/brogue/Light.c`, `updateMinersLightRadius`: a darkness status shrinks the player's light but never below a twentieth; `src/brogue/Globals.c`: luminescent fungus and glowing glyphs carry their own light, `FUNGUS_LIGHT`, `GLYPH_LIGHT_BRIGHT`). Borrowed: things that matter carry their own glow, so they are seen in the dark without the player's light reaching them.
- **DCSS** (`crawl-ref/source/areas.cc`, `haloed` and `umbraed`: a halo lights what stands in it, so a haloed monster is seen; an umbra hides). Borrowed: a lit thing stands out of the dark. Rejected: an umbra at sea; nothing on the sea hides in the dark by rule.
- **Don't Starve Together** (wiki *Moon Cycle/DST*: under a full moon the night is light enough to move without fire; wiki *Night*: in total darkness something attacks). Borrowed: the open night can be bright enough to act in. Rejected: darkness that harms, and a moon phase that changes it; the crossing already has its own pressure.

## Decisions

- **Moonlit sea, island night unchanged.** The island's night is a resource puzzle (fire, lamps, the raid at the nest); the crossing's night is a reflex puzzle that needs to be seen. 0.45 keeps the night reading as night in every capture.
- **Glints are drawing, not lights.** A `LightSpot` feeds host rules (the patrol's light term, `seen_tiles_at`); a rock that glints must not light the rider for the cutter. Glints live only in `NightDarkness`.
- **The lookout keeps its early call.** With the glints a lane beat is seen as it enters the sea, as by day; the lookout still calls it `early_lead_s` sooner. No call without a lookout was added: by day there is none either.
- **The raft's lamp keeps its worth at sea**: its pool is wider than the moonlit sight round the deck, and the cutter's "seen by your own light" rule still counts it.

## Risks

- A future sea threat drawn outside the lanes (a new carrier, a new boss) needs its own glint or it reads only inside the 6-tile sight. The shark and El Tigre's fin circle beside the raft, inside it.
