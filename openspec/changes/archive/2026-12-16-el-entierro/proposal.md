## Why

`docs/ISLANDS.md` lists "The funeral" as set piece 13 ("Any island after a companion dies": "Their body washes up; bury it (shovel, a phase, morale +15) or leave it (morale −15, gulls)"). Today a companion who dies ashore lies on its side and offers nothing, and one lost at sea is simply gone: the death costs the party nothing and asks nothing of it. This change gives the party the body back and a choice about it, the way the luto and the rite already do for a teammate.

## What Changes

- **The set piece** (`set_pieces/the_funeral.tres`, "El entierro"): no dice. It stands once for each companion who dies, on the island where the party has the body:
  - **Lost at sea:** on the first island the party lands on after the companion was lost, the body lies washed up on the shore: a beach cell beside the water, 6 to 14 tiles from the landing, picked from the run seed, the island's number and the companion. An island with no such cell (the buoy) passes it on to the next.
  - **Died ashore:** the body lies where it fell; its grave is dug on the nearest ground that takes a shovel (beach, dune, scrub, hammock or casuarina) within 6 tiles. With none, nothing stands.
  - The host sets `set_piece:the_funeral:<companion>` once the body has its place, and `set_piece:the_funeral:<companion>_enterrado` once it is buried.
- **The grave** (`Sepultura`, a new entity kind the host spawns, so every peer and a joiner have it): over a washed-up body it draws the companion's own figure lying down; over one that died ashore the companion's own body is the figure. Holding interact there digs a spadeful (2.5 s, 1.5 energy): one by hand, four with a tool that digs (the shovel-oar, which loses a use each time). The work stays in the ground between holds and any number of players dig at it. At twelve the body is laid in and the grave closes:
  - every living player within 5 tiles gains 15 Ánimo (never past their ceiling);
  - a cross with an epitaph of the luto's pool stands on the mound (the cross aura, the cross's visit line in la libreta), the mound stays, and the body that lay ashore is gone from every peer;
  - every player on the island reads «Marisol ya descansa bajo la arena.» with the companion's name.
- **Leaving it:** once per body, whichever comes first:
  - **The gulls:** 180 s of the island clock after the body came (never at night: they wait for dawn), the gulls come down and circle over it; every living player on the island loses 15 Ánimo and reads «Las gaviotas ya dan vueltas sobre Marisol.». The grave can still be dug after.
  - **Sailing away:** when a route takes the last living players off the island with the body unburied and the gulls not yet come, every living player of the run loses 15 Ánimo and reads «Marisol se quedó sin tumba allá atrás.».
- **First sight:** a player who first comes within 8 tiles of a washed-up body reads «El mar devolvió a Marisol a la orilla.» on their own screen, once.
- **Solo:** every step is one player's: a lone player digs it alone, is the one within 5 tiles, and is the one the gulls and the departure weigh on. No teammate is needed for anything.
- **The run bot** never has a companion, so it never meets a body; the bands are measured to show it.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `island-generation`: ADDED "The funeral" (where the body lies, once per companion, the flags).
- `survival-meters`: ADDED "Burying a companion" and "Leaving a companion unburied".
- `npcs-dialogue`: ADDED "A buried companion's body".
- `coop-networking`: ADDED "The funeral on every peer".
- `art-pass`: ADDED "The grave's look".

## Impact

- **Code:**
  - new `scripts/world/entierro.gd` (the keeper: the body's place, the dig, the burial, the gulls, the departure, the lines on every peer) and `scripts/world/entierro_tuning.gd`;
  - new `scenes/structures/sepultura.tscn` and `sepultura.gd` (the grave: its interactable, its synced work, gulls and close, its drawing);
  - `scenes/net/coop_session.gd`: the grave as an entity kind and `spawn_grave`;
  - `scripts/npc/companion_keeper.gd`: `lay_to_rest` (the host takes away a buried companion's body);
  - `scripts/levels/set_piece_sites.gd`: `allows` (a piece with no dice still obeys the GUT hook and the pins);
  - `scenes/levels/sandbar_island.gd`: furnishes the keeper on every island.
- **Data:** `resources/set_pieces/the_funeral.tres`, `resources/entierro_tuning.tres`, a `grave` row in `resources/tool_verbs.tres`, the prompt and five lines in `resources/hud_text.tres`.
- **Art:** none new: the companion's own figure, the pit's open look, the buried cache's mound and the gull's flight frames.
- **Tests:** `test_el_entierro.gd`, `test_el_entierro_solo.gd`, `test_el_entierro_net.gd`.
- **Docs:** `docs/ISLANDS.md` (row 13), `docs/CONTENT_MANIFEST.md` (`the_funeral`), `TASKS.md`.
