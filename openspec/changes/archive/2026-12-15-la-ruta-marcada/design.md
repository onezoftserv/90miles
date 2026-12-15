# Design: la-ruta-marcada

## Context

The libreta page (`libreta_page.gd`, ui-shell "Libreta page") draws the journey as a track with a mark and "Milla n" per stop. The forks (`los-rumbos`) are dealt per stop from the run seed (`Journey.offers(index, run_seed)`, no state), the heading of the next stop is `IslandTravel.heading_for` (synced to every peer and joiner), and the island the party stood on at each stop is in `IslandTravel.history`. The lighthouse's lookout (`Lookout`, `el-faro`) emits `looked_out(by_peer, found)` on every peer when a player reaches its top, and `RumboWords` writes what the top shows (every stop left, or the next one for a lesser vantage) on the notice row of every player who is on the island. So every fact the route needs is already on every peer; the one thing that is not is memory: once the lighthouse's line has scrolled away, nothing keeps what it showed.

## Goals / Non-Goals

**Goals:** the route lists each known fork's islands; the island taken and the heading stand out; what a lookout showed stays for the run; it fits the column in both languages; local only.

**Non-Goals:** a map screen of its own; choosing the heading from the page (the arrow post does that); marking the routes off each island (the lookout's hints already go to the notice row); the secret cay (never a mark, as now).

## Decisions

### D1. What a fork stop shows

Under the stop's "Milla n" label, the short name of every island the stop offers this run, one a line, in deal order. Each name is its own label so its tone can differ:
- a stop passed or the stop the party stands on: the island it stood on in ink, the other faded (the road not taken stays on the page);
- the next stop: its heading in ink (the first offer while nobody has turned the post, as `heading_for` gives it), the other faded;
- a stop beyond the next that a lookout showed: every name faded (no heading is set that far).
Faded is the route's own `AHEAD_ALPHA`. The current stop's miles stay red; its names stay ink (the party's red is for the mark and the miles).

### D2. What this peer knows

- **Every stop up to the next one.** The next fork is told to every player on landing (`RumboWords`), and every stop passed was the next one once. A joiner gets the same: its island keeper holds the history and the headings.
- **Beyond the next: only what a lookout showed.** `Libreta.seen_to` is the farthest stop a lookout's top has shown this peer's player; `see_ahead(index)` only raises it. The libreta keeper follows the island's lookouts (group `lookouts`, signal `looked_out`, as `RumboWords` does) and, when this peer's player is on the island (`CoopSession.off_island` false, the same test `RumboWords` makes before telling), raises it to the last stop the top shows: every stop left for `ALL_CHAIN_ISLANDS` (the lighthouse), the next stop for `NEXT_ISLAND`. It is kept with the libreta for the run (a restart of the island keeps it; a new run starts at 0).

Why the libreta: it is already this peer's record of the run, local and never sent, and the page already reads it. The path and the heading are facts every peer holds, so the page reads them from the island keeper rather than copying them into the libreta.

### D3. The page reads the keeper by name

The page must not name `IslandTravel` (its script preloads the island scenes, which name the HUD; the run HUD loads this page). As it already does for the libreta keeper (`Travel/Libreta`), it reads the keeper at `Travel` by name: `history` (an `IslandHistory`, a pure class the page may name) for the island at each stop, and `next_heading()` for the heading. `show_state` takes both as arguments (a stop-to-island Dictionary and a heading id, both defaulting to empty) so the tests can feed them without a run; `follow` passes what the keeper holds and redraws when either changes (they join the page's signature).

### D4. Short names

`ChainData.short_name_es` / `short_name_en` and `short_name(locale)` (the short name in the language, else the Spanish short name, else the display name). The route's column leaves 126 px right of the track at 8 px a letter, so "El cayo del manglar" (19 letters) cannot fit on a line; "Manglar" does. Data, not code: the six chains that can stand at a fork or end the run carry them: reef_traps "Arrecife"/"Reef", mangrove_maze "Manglar"/"Mangroves", lighthouse_caridad "Faro"/"Lighthouse", rock_colony "Piedra"/"Rock", storm_family "Tormenta"/"Storm", final_sandbar "Banco"/"Sandbar". The shipwreck reef (the owner's other chat, `wreck_freighter`) shows its full name until its file carries one: a note goes to the coordinator. A variant (the dark lighthouse) keeps its chain's short name: the variant is only known on landing, and the route names where the party went, not what it found.

### D5. Layout

The names stand one a line under the miles label, from `LABEL_X + 4`, as wide as the column. A first draft set them side by side ("Arrecife · Manglar"); the note font is 8 px a letter, so two names and a separator took 144 px of the 126 the column leaves right of the track, and the width test caught it. One a line, the longest name ("Lighthouse", 80 px) fits. The stops a fork can stand at (miles 20, 35, 52) are 14 to 17 miles apart (35 to 43 px on the 640×360 page): two names (20 px under the label) never meet the stop below. A test lays every fork of the shipped journey for the first 40 run seeds in both languages and checks every name inside the track and clear of the stop below.

### D6. Not marked

A stop that is not a fork (one offer): the sandbar, the coast cay, the final bar, and every stop of a journey with no stops (each test fixture that is a line) shows its miles alone, exactly as before. An off-graph cay is never a stop, so the secret cay is never named; a stop whose island in the history is not one of its offers (a fixture, a dev scene) lists its offers with none in ink.

### D7. Co-op and the joiner

Nothing new crosses the wire: the climb already reaches every client with a player on the island (`Lookout.receive_look`), each peer's keeper records it for its own player, the history and the headings are already synced and sent to a joiner. A joiner's libreta starts empty: it knows the forks up to the next stop (from the keeper) and nothing a lookout showed before it joined (it was not there).

### D8. Solo

The lone player is the host: they land, read the next fork in the libreta, climb the lighthouse alone and read every fork left; nothing needs a teammate. The solo test does it through the shell on a fixture journey with forks after the lighthouse.

## Reference games

- **Shattered Pixel Dungeon** `journal/Notes.java` (`LandmarkRecord(landmark, depth)`): the journal keeps, per depth, the landmarks the hero has seen, and only those. Borrowed: the record keeps what this player saw, per stop.
- **DCSS** `dgn-overview.cc` (`_get_seen_branches`, `stair_level`): the dungeon overview lists the branch entrances the player has seen and on which level. Borrowed: forks listed by stop, only once seen; rejected: an overview screen of its own (the libreta's route is our overview).
- **Brogue CE** `Rogue.h` (`MAGIC_MAPPED` beside `DISCOVERED`): magic mapping shows the layout of what has not been visited and the map draws it apart from what has. Borrowed: what the lighthouse shows is drawn faded beside the stops sailed.
- **Don't Starve Together** (wiki "Map", "Map Scroll"): the map remembers what each player has explored, and a scroll hands one player's map to another. Borrowed: each player's map is their own memory; rejected: handing it over (each peer's libreta knows what its own player saw; the notice row already told everyone on the island).

## Risks / Trade-offs

- [The heading is read live, so a page left open shows a turn made by another player at once] → that is the point (the scenario "A turned heading"); the page redraws only when the heading or the path changes.
- [A fork of three offers would not fit the column] → every fork deals two today (island 4 deals 2 of 3, island 5 deals 2); the width test runs over 40 seeds of the shipped journey, so a later stop dealing three fails it and must shorten its names or move the line.
- [A player who climbs and is captured before the next island] → the libreta keeps what they saw; the capture restarts the island and the libreta is the same run's.

## Open Questions

None.
