# Design: fruta-roja

## Context

- Nine plants carry `identify_group` (FRUTA: manzanillo, noni, jaguey, guanabana, hicaco, uva_caleta_unripe; HONGO: hongo_playa; HIERBA: guao, tabaco_silvestre) and the UNKNOWN tag; inside a group they share tags, stack size and weight (content-data "Unknown plants hide what they are"). `manzanillo` has `fixed_unknown_look = fruta_verde`. `identified_on_sight_by` exists and is empty everywhere; `Perk.IDENTIFIES_UNKNOWN_PLANTS` exists and no background carries it; `EffectData.Kind.IDENTIFY_ITEM` exists and nothing runs it.
- What exists of the game today: the item card hides an UNKNOWN item's notes, unless the player stands by Doctor Alfredo (`CompanionSkill.identifies_at`, `alfredo`); the pot never takes a plant of the game (`caldero_table`). Real names and icons show everywhere else.
- Only `hicaco` (islands 5-6), the wild tobacco (30% of a `monte` paraje) and the beach mushroom (Ramón's trade) reach a run. `test_item_sources` keeps the other seven on WAITS_ON "item-effects-runtime (identification)".
- Island furnishing pattern: `FoodSpots`, `NailonFinds` and `RouteFinds` lay host-only pick-ups in `SandbarIsland.place_pickups`, after the layout's own, with dice of their own from `BuriedCaches.layout_seed`, so nothing else on the island moves and the island's hash and canonical text never change.
- Session keeper pattern: `LightKeeper.of(session)` is made in `CoopSession._ready` on every peer under one name, simulates on the host, sends its state to clients, and answers `session.join_state_sent` for a joiner.
- Carry pattern: `RecuerdosKeeper.bring` sends the profile's carry to the host (`CoopSession.ask_carried` → `request_carried`) and the host bounds it; `close_run` writes the run into the profile and saves.

## Decisions

### D1. Looks are data, in one tuning file
`PlantLook` (id, group, `name_es`, `name_en`, `sprite`) is a Resource; `identify_tuning.tres` (`IdentifyTuning`) holds the 15 looks and every number of this change. That answers data-model-questions 2 ("the look pool needs a home"). Looks: FRUTA `fruta_verde` (the manchineel's, never drawn for another plant), `fruta_roja`, `fruta_amarilla`, `fruta_anaranjada`, `baya_morada`, `baya_negra`, `fruta_peluda`, `fruta_pinta`; HONGO `hongo_blanco`, `hongo_pardo`, `hongo_rojo`; HIERBA `hoja_ancha`, `hoja_peluda`, `hoja_brillosa`, `yerba_roja`. Each group's pool is larger than its plants, so a look says nothing across runs. Rejected: looks as their own content type (one more folder, catalog type and validator rule for 15 rows nothing else reads).

### D2. Every peer draws the run's looks from the run seed, with SHA-256
For each group, in id order: a plant with a fixed look takes it; the others take the group's remaining looks, shuffled (Fisher-Yates) by dice seeded with the first 15 hex digits of `sha256("<run seed>|looks|<group>")`, never the engine's `hash()` (the generation rule). No two plants of a group share a look in a run. Run seed 0 (tests, dev scenes) draws like any other seed. Every peer draws for itself from the run seed in the session's world state, which every client already holds (the islands are dressed from it), and draws again whenever that seed changes under it (a client that learns it on joining, a test, the island playground), so the looks are never sent. First built as the host's draw sent to clients, it was changed (2026-12-13) when a packet of looks arriving after a rematch had freed the client's session failed the rematch tests: what each peer can work out itself is not sent.

### D3. What an unknown plant shows
`PlantLooks.hides(item, at)` is true for an UNKNOWN item the party of `at`'s session does not know (no session: never hidden, so data tools and bare tests see real items). Readers ask `PlantLooks.shown_name` / `shown_icon` instead of `get_display_name` / `sprite` where a player sees an item that can be a plant: the bag slot, the item line and its tooltip, the card's title, a pick-up's icon and prompt, the take-fly, a bundle's contents (`Jaba`), the raft locker's list (`CajonPanel`), the shovel pit's (`Hueco`), and the hand-over floats (`ChangeFloats`). The card keeps the title, the weight, each use's verb with "¿?" in place of what it does, and the unknown note; it leaves out effects, capabilities, tool verbs, gear, fuel, spoilage, touch, recipes and the notes. The strip's effect line is "¿Qué hará?", and "X lo necesita más" never shows for it. The trade panel and the craft list keep real names: the trader names what he sells (D6) and a recipe names its input.
Verbs stay: the press must say what it does, every fruit shares EAT, and the mushroom is alone in its group. The two herbs differ (the tobacco smokes, the guao has no use), which is accepted: a bare hand learns the guao the moment it picks it up (D6), so an unnamed herb in a bag is the tobacco except under gloves. Rejected: a generic "Probar" verb on every unknown herb (it would run a smoke that needs a fire and refuse with the fire's name, which tells anyway).

### D4. One keeper per session holds what the party knows
`IdentifyKeeper` (child "IdentifyKeeper" of every `CoopSession`, made in its `_ready` like the LightKeeper) keeps `looks` (plant id → look id, drawn on every peer, D2) and `known` (plant ids, in the order learned). The host adds to `known` through `identify(id, said)` and sends the known list (`receive_state(known, said_id)`) on each change to the connected players of the session; a joiner gets it from `join_state_sent` when the party knows anything. A client's copy is display only: it never writes and drops a message that is not the host's, that is too long or that names a plant that is no UNKNOWN item. Solo is the same object with the local peer as host.

### D5. An unknown plant's use is never "nothing to do"
`ItemUser.check` skips the NOTHING_TO_DO test for an item the actor's party does not know. Reason: at full hunger and health a safe fruit would be refused and the manchineel eaten, which tells them apart; eating it is the test.

### D6. What names a plant (host)
1. Its first finished use (`ItemUser.use` returns true): eaten, smoked, rubbed on a fish.
2. A touch that lands: picking it up when at least one of its `pickup_effects` has its conditions hold for the taker (the guao; a gloved hand that the effect skips learns nothing).
3. Sight, every `check_s` (0.5 s): a living player whose background carries `IDENTIFIES_UNKNOWN_PLANTS` (the Médico), or whose background is in the plant's `identified_on_sight_by` (the ex-militar for the tobacco), names the plants in their own bag, on the ground within `sight_tiles` (3) and in another living player's bag within `show_tiles` (2).
4. Alfredo: a player within the reach of a companion with `IDENTIFY_PLANTS` whose skill works now (`CompanionSkill.identifies_at`) has the sight of rule 3 for every plant.
5. A trader's sale of it (`TradeKeeper._decide`, an item offer that went through).
6. `IDENTIFY_ITEM` with `ref_id` (a found text, a dialogue choice, a quest reward).
The card's own Alfredo rule goes: standing by him now names the plant for the party within half a second, so the card has nothing left to special-case.

### D7. Said on every screen
A plant named by D6 is said once on every peer's notice row at NEWS priority: "Fruta roja: ¡era noni!" / "Red fruit: it was noni!" (`IdentifyWatch`, bound like the WornWatch). Plants known from the profile at the start (D8) are not said. Feedback only.

### D8. Kept for good, brought by each player
`Perfil` gains `plants` (section `plantas`, key `known`, at most 32 ids). `RecuerdosKeeper.close_run` adds every plant the keeper knows to the profile on any end of the run (death, return, landing; GAME_DESIGN §14 "All of them, forever"). `RecuerdosKeeper.bring` sends the profile's plants with the rest of the carry: the host (or a solo peer) identifies them silently; a client's go through `ask_carried`, which gains the list, and the host keeps only ids of UNKNOWN items (the same bound-but-trust rule as la-herencia's recipes). Rejected: run-scoped identification (crafting-inventory's old text); the GDD's carry-over table and endings-progression already say "all plant identifications".

### D9. The plants grow on the islands
`Matas.furnish` (in `SandbarIsland.place_pickups`, after the nailon) lays `per_island` (3 to 4) plants on every journey island, none on an off-graph one (the secret cay): ordinary pick-ups on DUNE and SCRUB cells a player can walk to from the landing, at least `min_walk_tiles` (6) from it, `apart_tiles` (3) apart, never on a cell the layout lays a pick-up on (BEACH when the island has too few). On `manzanillo_chance` (0.5) of islands one of them is the manchineel; the others are drawn by `spawn_weight` among the other UNKNOWN items (the guanábana 0.25). Dice of their own (`BuriedCaches.layout_seed ^ SEED_SALT`), so no other dice of the island change, its hash stays and no other pick-up moves: they are laid after the island's furnishings (salt, the net, route finds, the nailon) and before the layout's own pick-ups, whose cells they never take. Other systems may still play differently around them (the run bot's pinned seed changed, task 5.3). Not scaled by party size (a gamble, not a ration); never laid again on the same island. ISLANDS.md's "3–5" becomes 3-4: the reefs were just thinned (el-recorte) and a veteran who knows every plant eats the safe ones (measured, tasks 5.3).

### D10. The Médico and the ex-militar
`medico.tres` gets `perks = [IDENTIFIES_UNKNOWN_PLANTS]` (CHARACTERS: "full Médico (identifies every plant)"); `tabaco_silvestre.tres` gets `identified_on_sight_by = [ex_militar]` (content-batch-9's note, ITEMS "Ex-militar identifies on sight").

### D11. The bot
The run bot's careful and veteran players use and gather only plants their party knows (`PlantLooks.hides`); the novice eats an unnamed fruit like any food. A meta run's "carry" part writes every plant into the profile, so a veteran knows them all. With nothing naming a plant for a careful bot, its runs differ only by the new pick-ups lying about.

## Reference games

- **Shattered Pixel Dungeon:** `ItemStatusHandler` (items/ItemStatusHandler.java) gives each potion and scroll class a random label and image per game, keeps the `known` set, and saves both; `Potion.setKnown`/`Potion.identify` name the kind for the rest of the game the first time one is drunk. Borrowed: D1-D2's label and image per run, D6.1's identify-on-use and the "known" set of D4. Rejected: scrolls of identify (the Médico's sight and Alfredo fill that role) and the run-only scope (the GDD keeps identifications for good, D8).
- **Brogue CE:** `shuffleFlavors` (Items.c) shuffles the colour, wood, metal, gem and title tables at the start of a game; `identify` and `autoIdentify` name a kind when its effect is evident. Borrowed: one shuffle per group from the game's seed (D2), and the effect that names itself (the guao's burn, D6.2). Rejected: player-written "call" names.
- **DCSS:** `item_type_known` and `identify_item` (item-name.cc, items.cc) keep per-kind knowledge; `shoptype_identifies_stock` (shopping.cc) makes some shops sell identified goods. Borrowed: the trader names what he sells (D6.5). Rejected: the identification scroll and per-item (not per-kind) flags.
- **Don't Starve Together** (wiki "Red Cap", "Green Cap", "Blue Cap", "Scrapbook"): the caps' mixed effects are learned by eating, and the scrapbook fills in what a survivor has seen. Borrowed: the gamble of eating an unknown cap (D5), and knowledge written down for later runs (D8). DST has no identify game of looks; nothing else taken.

## Risks

- A HUD reader left on `get_display_name` would leak a plant's name: the readers are listed (D3) and the solo test walks a plant through the ground, the bag, the card, the item line and a bundle.
- More food for a veteran who knows every plant: measured against la-medida's bands (tasks 5.3); `per_island` is the lever.
