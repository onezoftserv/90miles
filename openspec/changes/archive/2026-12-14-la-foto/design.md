# Design: la-foto

## Context

Ramón today: `npcs/ramon.tres` stands on the first reef (island 3, `reef_traps`, beside `lobster_traps`) and in the coast cay's cove when La Esperanza II is offered (`la-caleta`), at most two islands a run; one favour (`ramon_la_nasa`, 2 driftwood); a trader; watched lines under the inspector; a greeting that remembers the sandbar boat (`rode_with_ramon`). `NpcTalk` reads one favour (`quests[0]`); `NpcKeeper._pay` pays it and tells every peer (`set_quest`). Companions join on their first talk (`CompanionKeeper.talk`); the lot (`CompanionLot`) plans the companions whose first rule names no route, and the keeper never stands more than three. `FoundPages` lays found pages beside a POI on the first islands that have it, without touching generation. Keepsakes open from lifetime counts in the profile (`Recuerdos.earned`); `EffectData.Kind.JOIN_PARTY` and `UNLOCK_KEEPSAKE` exist in the data model and nothing reads them. `los-finales` made endings read run flags on every peer and let an NPC that never joined fill a role.

The islands thread is building branching paths and new chains: island 6 becomes the final approach (`final_sandbar`), and the shipwreck reef (island 5) will place this change's `balsa_del_hijo` POI. Their "last island" API is `Journey.is_last(index)`.

## Goals / Non-Goals

**Goals:** *La foto* end to end with exactly one offline player and in co-op; Ramón's ending lines; the general pieces later quests reuse (later favours, joining by a favour, keepsakes from a favour, a page that waits for a later island, a rule for the last island).

**Non-Goals:** *Las nasas*, anything remembered between runs, the shipwreck reef, Caridad and Rodríguez.

## Decisions

### D1. The photo is a found page, not a generated POI's loot
Two rows of `found_pages.tres` lay `foto_del_hijo`: beside `balsa_del_hijo` (listed first) and beside `balsa_vacia`, both `from_island = 4`, `islands_per_run = 1`, `scaled_by_finds = false`. Rows of one item share its island count (they already do: `_laid_on` is keyed by item), so the photo lies on the first island from 4 on with either raft, once a run; a lay call lays one item once, so an island with both rafts gets one photo, beside the first row's raft. An island that loads again gets it again, as every page does. Why: no generator change (no island changes shape, and the bot's seeds and the island tests keep their numbers), and the shipwreck reef gets the right raft for free once the islands thread lists `balsa_del_hijo`. Rejected: adding the photo to a POI's loot (changes every reef's loot draw) or a new reef POI (changes every reef's layout).

Today every reef has an empty raft, so the photo lies on island 4. After the forks, a run whose islands 4 to 6 have neither raft has no photo, and *La foto* cannot be done that run: the son's raft is "a wreck on a later island", not on every path. `kept_overboard` keeps it with a rider who falls in (the son wrapped it in nylon), so the sea does not end the quest.

Whether a row is due on an island is one pure rule, `FoundPages.due(page, index, laid_islands, rate)`: never before `from_island`; again on an island it lay on; else while its item lies on fewer islands than its count, times the find rate only for a row `scaled_by_finds`.

### D2. Ramón waits on the last island
`NpcSpawnRuleData.last_island` makes a rule hold only on `Journey.is_last(index)`, inside its own range. Ramón's third rule: `last_island`, `min_island = 3`, no chain, no POI (the landing rule: 3 cells from the landing, where his boat would put him in). `max_per_run` 2 -> 3. The rule comes after his reef and cove rules, so a three-island journey whose last island is his first reef keeps him by the traps. `min_island = 3` keeps the two-island test journey (`ShortJourney`) unchanged. Why the last island: the design puts him there ("he comes with you on the final crossing"; his line at *El pilote*), and a quest that brings something back needs him ahead of the party, never behind it.

### D3. Favours by list
`NpcTalk` keeps the first favour as `quest` (every existing rule and test reads it: offer, active, after, met_after, `quest_done`) and adds a done set for every favour. `payable(actor)` is the first open favour in list order whose steps all hold for the actor; `can_pay` asks it; a paying talk pays it and returns its id; the prompt words its `<quest>_prompt`. A talk with no actor (the old tests) pays the first favour, as before. On a first meeting the greeting plays and then the first favour's offer, unless the actor can already pay a later favour that has an `_offer` state (even when they could pay the first too): then that one plays, so Ramón asks for the photo instead of offering the trap to someone holding his son's picture. The hold still pays in list order, so someone holding the wood and the photo gets the trap's pay first and the photo's next: he joins on the photo, after which his trap could never be paid. `quest_done` becomes a property over the done set, so `place`, `set_quest` and the joiner path stay as they are for the first favour; a new `set_favour` RPC tells every peer about later favours, and a joiner about every NPC's (not only the standing ones: Ramón walks with the party once his is done). `set_favour` from anyone but the host is ignored, like `set_quest`. Rejected: a quest log or quest states on the HUD (v1 has no quest log; "One favour").

### D4. Joining by `JOIN_PARTY`
`NpcKeeper._pay` reads `JOIN_PARTY` itself (EffectApplier has no NPC to move): the named NPC (the favour's own when `ref_id` is empty) joins through the companion keeper, deferred to after the talk, so the talk panel still has its speaker (Papo's join does the same). An NPC whose own favours pay its joining (`CompanionLot.joins_by_favour`) is skipped by `CompanionKeeper.talk`, by `lot_rule` and by the keeper's three-a-run budget: Ramón stands by his own rules and joins only for the photo. Why the existing effect kind and no new field: the favour's rewards say what happens, and the data model already names it. A favour paid while he stands on an earlier island (a party sent back by a capture) makes him join there; he then travels with the party from that island on, which the design allows (he comes on the final crossing either way).

### D5. Keepsakes from a favour: a run flag
`EffectApplier` applies `UNLOCK_KEEPSAKE` as the run flag `keepsake_<id>`. At the run's end `RecuerdosKeeper.close_run` opens, besides what the lifetime counts earned, every keepsake a `keepsake_*` flag names (`Recuerdos.open_from_flags`), names it on the summary and saves once. Run flags reach every peer (`los-finales`), so every player of the party opens it in their own profile, which is the design's "unlock for the party". The knot keeps its §14 unlock (three raft crossings); the hint names both. Rejected: a profile count per quest (a key per quest, and every keepsake would need a field naming its quest).

### D6. Ramón as a companion
A companion block like Papo's flask (100, fills from rain, coconut, still and well water, suero, rum; thirst x1.0), one seat, no skill, can swim. Rejected: acting as a Pescador (its mania drains Ánimo away from water), and a crossing skill (the knot is already his crossing reward). His companion talk is a `chat` variant on `companion_ramon_alive` (priority 1): `CompanionKeeper.used` now passes the talking player to `state_lines`, so a state's variants hold for companions as they do for standing NPCs (no companion has a conditioned state today). He gets flask lines of his own.

### D7. The endings
Roles on `ramon.tres`: `beach` in *Todos* and *El Niño* (ARRIVED), `pier` in *Los que llegamos* (ARRIVED), `empty_chair` in *Los que llegamos* for DIED and, with its own line, LEFT_BEHIND (as Alfredo's), `deck` in *Devuelto* (ANY, `companion_ramon_alive`), and the mention at the `pier` of *Los que llegamos* (ANY, `rode_with_ramon` and not `ramon_photo`). *El Niño* gains a `beach` slot after Yunior's first step (only Ramón fills it today; the other companions keep their Todos-only roles) and *Devuelto* a `deck` slot after its deck page. An empty slot adds no page, so every existing scene keeps its pages. A Ramón who joined and stayed on the island while the party was caught at sea still reads as taken with them in *Devuelto* (nothing records who was aboard a failed crossing); the line works either way, since the patrols know him.

### D8. "Took his boat without him"
In v1 La Esperanza (sandbar) and La Esperanza II (cove) never sail without Ramón at the helm (`la-esperanza`, `la-caleta`), so no run takes his boat without him. The mention reads the nearest case: the party rode his boat (`rode_with_ramon`) and he did not come at the end (no `ramon_photo`).

### D9. The trade panel after he joins
`TradeKeeper.talk_finished` opens the panel only while the trader's standing figure is there: after the hand-over he joined and the figure went, so the panel would open on nothing and close a frame later.

### D10. His son
"Rolandito", a made-up name; no real person.

## Reference games

- **Shattered Pixel Dungeon**: `Wandmaker.interact` checks the hero's belongings for the quest item once the quest is given and pays when it is there; `Wandmaker.Quest.spawnWandmaker` and `Ghost.Quest.spawn` place the quest by level generation on certain depths only. Borrowed: an item lying further on that the NPC asks for, checked in the pack on talk (D1, D3). Rejected: the quest giver vanishing once paid; ours joins (D4).
- **Brogue CE**: `freeCaptive` and `becomeAllyWith` (Movement.c) turn a shackled captive into an ally that keeps its own stats. Borrowed: an NPC that becomes a follower by an interaction. Rejected: the captive asks nothing; ours asks a favour.
- **DCSS**: `add_companion` and `move_companion_to` (god-companions.cc) keep a record of followers that travel between levels. Borrowed: the record of a companion that joined anywhere (our `CompanionKeeper` members already do this; joining by a favour reuses it).
- **Don't Starve Together** (wiki pages "Glommer's Flower", "Hermit Crab"): an item that makes a creature follow, and a character whose tasks come one after another with a reward each. Borrowed: several favours on one NPC, each with its reward (D3). Rejected: friendship levels (no trust meter in v1).

## Risks / Trade-offs

- A run on a path with no raft from island 4 on has no photo (D1). Accepted: it is a later wreck, not a promise of every run.
- The photo laid again on a reloaded island can make a second photo after the first was handed over; it opens nothing (the favour is done once a run).
- `test_item_icons`, the art recipe count and island tests that count pick-ups on island 4 may move with a new item and a new pick-up; they are re-pinned with a dated note.
