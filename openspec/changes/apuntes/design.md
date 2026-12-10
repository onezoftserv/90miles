# Design: apuntes

## Shape

- **Data.** `ApuntesTable` (`game/resources/apuntes.tres`, scripts in `game/scripts/apuntes/`): the watch time (10 s), the sight (9 tiles; a row may set its own, the boat's is 18), how many notes are in use (3), the speed under which the watcher counts as still, the drawing's sizes and colours, and one `Apunte` row per creature kind: the entry (es, en), the perk and its line, the brain states in which the creature is on to someone (`aware_states`), away (`away_states`) or to be marked (`mark_states`), `calm_only` for kinds that stir, and `needs_unspotted` for the patrol.
- **`Apuntes`** (pure state, one per peer per run): `observe(kinds watched this frame, delta)` counts unbroken seconds per kind and returns the kinds written; `toggle`, `active(kind, perk)`, `listing(locale)`.
- **`ApuntesKeeper`**, a `Node2D` child of the run's `IslandTravel` named `Apuntes`, made by `LibretaKeeper.attach` beside the libreta's keeper. Each drawn frame it reads what this peer already holds: its own player's movement, velocity and open eye (`spot_shown`), and every creature's synced `state_id`, `stir_level`, squad state and landing. It writes through `LibretaKeeper.note` (the first-voices path: once per key, shown on the card, kept in `entries`, so the run summary and the page list it with no change of theirs), and draws the pencil line and the marks in the world on this screen.
- **The page.** `LibretaPage` reads the keeper by name (`Travel/Apuntes`), lists the notes under the lines as buttons ("✓ Cangrejo: Marca al cangrejo…" in use, "· …" kept), and a press toggles. Left and right walk the buttons and "Volver"; up and down still scroll.

## Decisions

1. **Local, like the libreta.** Whether a creature is "on to someone" is read from state every peer already has, so nothing is sent, a client cannot cheat anyone but itself, and the perks may only draw. That fits CLAUDE.md: art is client-side and never changes the simulation.
2. **"Unseen" is the creature's own state, not a new detection rule.** Creatures: the brain state is none of the row's `aware_states` (a crab that is seeking or chasing, a shark that circles). Kinds that stir (nests, the tied dog): stir level 0. The patrol: the watcher's open eye is shut and the boat is neither away nor on an alert.
3. **"Earlier windup" is a mark on the state before the windup.** The windup itself is host-timed and synced; drawing it sooner would lie. The note instead marks the moment the creature picks a target (`SEEK`, `INVESTIGATE`, `GATHER`, `POINT_SEARCH`), which is the earlier tell a watcher would have learned.
4. **"Patrol warning one step sooner" is the landing beach.** The landing's sound steps and the horizon chip belong to patrol-sounds and are not edited. With the boat's note in use the beach is marked in the world as soon as the dinghy is lowered, before the first oar step is close.
5. **A new note goes in use while there is room**, so a player who never opens the page still gets three perks.
6. **Sight is a distance.** `scripts/fov.gd` is not consulted; the island's scrub does not hide a creature from the notebook. Noted as a risk.

## Reference games

`reference/` is not cloned in this checkout, so nothing was read from the three roguelikes' sources; what follows is from the project's own notes (`docs/REFERENCE_DST.md`, the DST study) and general knowledge, in our own words. No code, data, number, name or text is copied from any game.

- **Don't Starve Together**, wiki pages *WX-78* and *Bio Scanalyzer*: studying a living creature for a few seconds yields something specific to that creature, and only a limited number of such gains can be fitted at once. Borrowed: watch a creature for a set time, one reward per kind, a small cap on how many count. Changed: ours needs no device and asks that you are not noticed; the reward is knowledge drawn on your screen, never a stat. Rejected: per-creature stat modules and a charge that runs down.
- **DST**, wiki page *Science Machine*: knowledge kept by the player for the world. Borrowed: a note lasts the run.
- **Shattered Pixel Dungeon**: the journal's bestiary fills in as creatures are met (the catalog and bestiary journal pages). Borrowed: one page entry per kind, listed in the notebook.
- **DCSS**: the monster description screen tells what a creature can do once you see it (`x` then `v`). Borrowed: the entry says, in words, the tell to look for. Rejected: showing numbers.
- **Brogue CE**: its sidebar marks whether a monster has noticed you. Borrowed: the aware mark over a creature. Ours is earned per kind instead of always on.
- Open task: read the three sources once `reference/` is cloned and name files and functions here (tasks.md 4.2).

## Risks

- The last libreta line of a run is what the next run's sandbar note reads; it can now be a note about a crab. first-voices already allowed that for people met.
- No line of sight: a creature behind scrub can be watched. Tune `sight_tiles` or add the FOV check after playing.
- The seagull, the two nests, the hutía and the tied dog give no perk; their rows have the fields for one.
