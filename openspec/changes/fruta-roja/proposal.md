# Proposal: fruta-roja

## Why

The identify game is half built and none of it reaches a player. Nine plants were written for it in content-batch-3 (manchineel, guao, jagüey, sea grape, coco plum, guanábana, noni, the beach mushroom, wild tobacco), each in a look group so nothing on the item gives it away, but nothing assigns them their run's look, nothing identifies them, and their real names and icons show everywhere. Because a plant on the ground would give the game away, the plants were never laid on any island (`test_item_sources` lists seven of them as waiting on this change), so a player never meets the "fruta roja" the design is built around (GAME_DESIGN "Identification": "Unknown fruit shows as 'fruta roja' until someone eats it or an NPC names it ... Once one player learns a plant, the party knows it"), and the Médico's one promise ("identifies every plant on sight") does nothing. The owner listed plant identification among the big v1 pieces still missing (2026-12-13).

## What Changes

- **A run's looks.** Every run gives each unknown plant a look from its group's pool: a fruit is "Fruta roja", "Baya morada", "Fruta peluda"...; the mushroom "Hongo blanco", "Hongo pardo" or "Hongo rojo"; an herb "Hoja ancha", "Hoja peluda"... The manchineel is always the small green apple ("Fruta verde"). Two plants of a group never share a look in one run. Every peer draws them from the run seed, so all show the same and nothing is sent.
- **An unknown plant shows only its look.** Until the party identifies it, a plant shows its look's name and icon on the ground, in the bag, on the card, on the item line, in the pick-up float and in a bundle's or locker's list. Its card shows its weight, its verbs with "¿?" for what they do and the unknown note; the effect line says "¿Qué hará?". Nothing that would tell (what it restores or costs, what it touches, what it is good for, its notes) shows, and its use is never refused as "nothing to do", since eating it is the test.
- **What names a plant.** The first finished use of it (eat a fruit, smoke the herb, rub the mushroom on a fish); a touch that burns (the guao); a Médico seeing it (in their bag, on the ground within 3 tiles, or in a teammate's bag within 2 tiles), and the ex-militar the same for the wild tobacco; Doctor Alfredo beside a player; a trader selling it; a found text or a dialogue that names it (`IDENTIFY_ITEM`). The party learns it at once, and every screen says so on the notice row ("Fruta roja: ¡era noni!").
- **What one learns, the party knows.** One keeper per session holds the run's looks and what the party knows; the host sends what the party knows to every client when it changes, and a joiner gets it on arrival.
- **Kept for good.** Every plant identified in a run goes into the player's profile when the run ends, whatever ended it, and the next run starts with those plants known (endings-progression "Experiencia carry-over": "all plant identifications"). In co-op every player's profile brings its plants, and the party knows them all.
- **The plants grow on the islands.** Every journey island now holds 3 or 4 unknown plants on its dune and scrub, a walk from the landing, with dice of their own on cells nothing else uses (so nothing else on the island moves): one is the manchineel on half the islands, the rest drawn by their spawn weight (the guanábana is rare). Never on the secret cay; not scaled by party size; never laid again.
- **The Médico has the perk.** `medico.tres` gains `IDENTIFIES_UNKNOWN_PLANTS`; the ex-militar knows the wild tobacco (content-batch-9's note).
- **The bot plays fair.** The run bot's careful and veteran players use only plants the party has named; a veteran's carried profile knows them all; a novice eats an unknown fruit like any food.

## Capabilities

### Modified Capabilities
- `crafting-inventory`: MODIFIED "Identification"; ADDED "The run's looks", "An unknown plant hides what it is", "What names a plant", "Every peer knows what the party knows".
- `inventory-hud`: ADDED "An unknown plant on the HUD".
- `island-generation`: ADDED "Unknown plants on the islands".
- `endings-progression`: ADDED "Identified plants are kept".

## Impact

- Data: `resources/identify_tuning.tres` (new `IdentifyTuning`, with 15 `PlantLook`s and the plants' numbers on the islands); 15 own-work look icons in `assets/art/items/looks/` with their `License.txt`, made by `tools/art/plant_looks.py`; `medico.tres` perks; `tabaco_silvestre.tres` `identified_on_sight_by`; `hud_text.tres` lines.
- Code: new `PlantLook`, `IdentifyTuning`, `PlantLooks` (the run's assignment and what a peer shows), `IdentifyKeeper` (the session's knowledge, its checks and its messages), `Matas` (the plants on an island), `IdentifyWatch` (the notice line); the session makes the keeper; `ItemUser` (never "nothing to do" for an unknown plant; a use identifies), `WorldItem` (a touch identifies), `TradeKeeper` (a sale identifies), `EffectApplier` (`IDENTIFY_ITEM`), `SandbarIsland.place_pickups` (the plants), `Perfil` (section `plantas`), `RecuerdosKeeper` and `CoopSession.ask_carried` (the carry), and the HUD and card readers (`StripSlot`, `InventoryStrip`, `ItemCardText`, `WorldItem`, `WorldItemLook`, `TakeFly`, `ChangeFloats`, `Jaba`, `CajonPanel`, `Hueco`).
- Bot: `RunBot` skips unnamed plants (but the novice), and a meta run's carry knows every plant.
- Tests: `test_fruta_roja.gd` (looks, the keeper, what shows, what names, the carry), `test_matas.gd` (the plants on an island), `test_fruta_roja_solo.gd` (exactly 1 player, offline, through the real shell), `test_fruta_roja_net.gd` (host and client, a joiner); `test_item_sources.gd` loses the plants' WAITS_ON entries.

## Solo

Everything works for one offline player: the looks, the plants on the islands, eating to learn, the Médico's sight on their own bag and the ground, Alfredo, the traders, the notice line and the carry to the next run need nobody else. The teammate's bag (shown to a Médico within 2 tiles) is the only co-op extra, and a solo Médico reads their own bag instead.
