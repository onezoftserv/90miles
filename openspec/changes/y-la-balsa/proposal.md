> v2. Not to be built before 1.5 is out (`docs/v2/new-content.md`, part 2). Third in the building order, after `quien-es-el-ultimo` and `vecinos-de-mar`. Written on 2026-12-22 against main at `8d7331fd`; check the file names again before starting.

## Why

Islands 3 and 4 ask nothing. A careful player alone stays 82 seconds on the one and 78 on the other: the wood lies beside the raft, the mend takes 26 seconds, and off they go. And the raft is always the answer: there are thirteen other ways off the islands, finished, and nobody has a reason to try one. This gives the reason. In one run of two, on one of those two islands, somebody has your raft. He is not a thief. One is there to protect it from you, and the other is there to sell it to you.

## What Changes

- **Somebody comes for the raft you landed with**, on island 3 or 4, once a run, in one run of two: the clerk who impounds it (*Retenida*) or the man who is already selling it (*En venta*). He comes 20 seconds after the landing, or the moment somebody starts to mend it or to push it off. While he has it you may mend it, fit it and open its box, and not sail it.
- **Three doors, and none is free.** *Wait*: his working day is eight hours, four minutes of play, and you may lie down under his own beach umbrella and let them go by; the norte does not build meanwhile, and thirst does. *Pay*: below. *Leave another way*: the raft stays behind, with whatever is on it, and no boat takes it in tow.
- **The clerk** opens three folding windows and is all three of the people in them. Three stamps, never starting at window one, and with the third he keeps one thing off your raft "as evidence", which he names before you start. Or you cut his chain with a machete or a pair of pliers, which break with it.
- **The seller** wants goods for it, counted in coconuts, the only currency that never drops. Or you tell him it is yours, and he asks about its last crossing: what it ran into last, how many times it ran into something. Right, and you only owe him for the parking. Wrong, and the price goes up.
- **It is remembered**: a line in the libreta, one on the last page, and a word from Ramón.
- **Not in a new player's first four trips**, and not the same card twice running when there is another that waits: `quien-es-el-ultimo` learns to pass over a number that brings something its player is not up to yet.
- **Solo:** every door can be used by one person. **With friends**: one stands at each window, one keeps the seller talking while another unties the raft (and leaves it a little loose), and everybody has an opinion about whether the sail is worth it.

The plan's other three cards (borrowed, with a tenant, dried out) and the raft you left behind, for sale on the next island (`se-vende-balsa`), are changes of their own.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `escape-routes`: ADDED "Somebody has your raft", "A held raft", "Waiting him out", "Leaving the raft to them", "A held raft and a run put down"; MODIFIED "A boat tows the raft" (not while somebody has it).
- `npcs-dialogue`: ADDED "The clerk and his three windows", "The evidence", "The chain", "The man who sells your raft", "Proving it is yours", "Untying it while he asks", "Ramón heard about the raft".
- `crossing`: ADDED "What the raft ran into".
- `survival-meters`: ADDED "Waiting for the raft".
- `coop-networking`: ADDED "The held raft on every peer".
- `ui-shell`: ADDED "The goal row while somebody has the raft", "The seller's panel".
- `endings-progression`: ADDED "The raft's turn", "The raft on the last page"; MODIFIED "The host's next number" (of `quien-es-el-ultimo`, as `vecinos-de-mar` left it: numbers a player is not up to yet are passed over while drawing, so the rule holds always and not nearly always), "NPC memory" (two exceptions more: their second opening goes by the book).
- `libreta`: ADDED "The raft in the libreta".
- `art-pass`: ADDED "The clerk, the seller and their things".

## Impact

- New: `scripts/world/raft_deck.gd` (what the number deals), `raft_holder.gd` (the keeper), `raft_holder_tuning.gd`, `retenida.gd`, `en_venta.gd`, `scenes/world/ventanilla.tscn`, `raft_holder_person.gd`, `scenes/ui/venta_panel.gd`, `resources/raft_holder_tuning.tres`, `resources/npcs/el_funcionario.tres` and `el_vendedor.tres` (voice, name and ending lines; no spawn rule), `resources/dialogue/balsa.tres`, six looks (the clerk's bare head and his three caps, the seller, the customer), four drawings (the umbrella with its shade, the windows, the chain with its seal) and two gestures, all drawn already: `docs/v2/art/y-la-balsa.md`.
- Changed: `scripts/routes/island_routes.gd` and `route_refusal.gd` (two reasons more), `raft_tow.gd` (a held raft is not towed), `scenes/structures/raft.gd` (`take_fitting`, what its launch point does while held), `scenes/ui/interact_prompt.gd`, `scenes/ui/call_windows.gd` (how high a speaker's words hang), `scripts/npc/npc_look_data.gd` (`gestures`), `scripts/ui/objective.gd`, `scripts/world/rest_keeper.gd`, `scripts/ai/creature_spawner.gd` (the stay stands still), `scenes/crossing/crossing.gd` and the callers of `hit_vessel` and `hole_vessel`, `scripts/crossing/crossing_result.gd`, `scripts/run/run_snapshot.gd`, `run_save.gd`, `run_save_keeper.gd`, `party_save_keeper.gd`, `lo_que_trae.gd`, `quien_sigue.gd`, `libreta_keeper.gd`, `scenes/levels/sandbar_island.gd` (furnish), `scripts/levels/island_travel.gd` (left behind), `scripts/audio/habla_voice.gd`, `resources/tool_verbs.tres`, `run_save_tuning.tres`, `hud_text.tres`, `resources/dialogue/ramon_talk.tres`, `tests/hooks/pre_run.gd`, `tests/helpers/run_bot.gd`, `tests/manual/coop_full_run.gd`.
- Documents: `docs/GAME_DESIGN.md`, `docs/CHARACTERS.md`, `docs/ISLANDS.md`, `docs/CONTENT_MANIFEST.md`.
- About 3,200 lines: 1,150 of code, 500 of data and words, 1,300 of tests, 250 of documents. In two pull requests: the clerk with everything the two share (1,900), then the seller (1,300).
- No island, crossing or person already in the game is dealt differently. It raises the seed's version ("the series", change `la-serie`) if that exists by then, because the same number now brings somebody more.
