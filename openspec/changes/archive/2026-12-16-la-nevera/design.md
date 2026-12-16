## Context

- `docs/ISLANDS.md` §3 lists the tourist boat wreck's finds: "Tarp ×2, life vests ×2, a cooler (sealed storage), rum". The mangrove key's sunk tour boat (`pois/lancha_turistica.tres`, the maze look's signature) lays the tarps, life vests, rum, inner tubes, rope and a flare, but no cooler. TASKS keeps "the tour boat's cooler (sealed storage)" open among the el-manglar follow-ups. Set piece 1 ("The floating cooler") would later want the same item.
- crafting-inventory's "Stashes" already names "lidded jug, cooler, buried bag" as the sealed containers crabs and gulls cannot open. `docs/REFERENCE_DST.md` asks for "the cooler a half-rate container on top of being theft-proof" and for spoilage "multipliers as data (sun faster, sealed cooler slower)".
- The jaba amarrá (`jaba-amarra`) is the game's one sealed container:
  - An open bundle on the ground (`JabaAbierta`, the ground recipe `jaba_abierta`) takes whole stacks; a hold ties it into one slot whose `InventorySlot.bundle` holds the stacks.
  - Thieves, recipes and uses never see inside. Lockers, pits, hand-overs and the wire carry it whole, and a capture searches it.
  - Opening it is an OPEN use that leaves the cloth.
  - All its numbers are one `JabaTuning` (`jaba_tuning.tres`). The inventory reads one `bundle_spoil_factor`, copied from that tuning, for every bundle.
- `ItemData` has an old "Container" group (`container_slots`, `container_accepts_tags`, `container_sealed`) that nothing reads; the jaba sets `container_sealed` as a note.
- Food spoils only in inventories: a player's, a cajón's, a pit's, a crossing's hold. The stacks lying on an open bundle are no inventory, so they never turn.
- A ground structure's scene is `scenes/structures/<recipe id>.tscn`, made the same way on every peer (`SitePlacer.make_structure`). Taking a structure down (`Dismantle`) always reads "Desarmar" and the recipe's name.
- `SpawnEntryData.laid_last` (las-plumas) lays a POI's row after the starters, so the row moves nothing. A new row still changes the island's text, and the load-time dice seeded from it (plants, buried caches) re-roll (the el-escondite lesson).

## Goals / Non-Goals

**Goals:**
- The tour boat lays an empty cooler. A player sets it down, fills it with up to 4 stacks, closes it and carries it as one sealed slot, in which food turns at half pace and nothing steals.
- The cooler opens back into the bag and leaves the empty cooler, to be filled again; it costs no rope or cloth.
- The second container comes from data, through the jaba's tested path, not a second container system.
- Solo: one offline player does all of it alone.

**Non-Goals:**
- Set piece 1 (a closed cooler adrift with food, sharks circling). A pick-up that holds a bundle does not exist yet; that set piece brings it.
- A panel to take one stack out of a closed cooler. It opens whole, as the jaba does.
- Ice, cold drinks, wet tinder kept dry, or the storm's `destroy_flags`. None of them exists for the jaba either.
- Coolers anywhere else: the river mouth's launch, traders, the village.

## Decisions

### D1. The cooler is a second kind of sealed bundle

The cooler reuses the jaba's whole path: the open structure on the ground, the sealed slot, opening by use, lockers, pits, the wire, hand-overs, capture and salvage. Only its numbers and words differ, and what opening leaves.

Rejected:
- **A sub-inventory with its own panel** (the cajón's `CajonPanel`). It is a second UI for the same idea, and it would need theft, wire and weight rules of its own.
- **A raft fitting** (a second cajón). The docs list the cooler among the boat's finds, a thing to carry; a fitting stays on the raft.
- **A ground larder** (the hueco's way). It is left on the island when the party sails, and a cooler is meant to travel.

### D2. Kinds of bundle are data

- `JabaTuning` remains the numbers of one kind. It gains the three HUD word ids that were constants in `JabaAbierta`: put, tie and no-room. Their defaults are the jaba's, so `jaba_tuning.tres` keeps its numbers.
- The cooler's numbers are `nevera_tuning.tres`.
- A closed item names its kind (`ItemData.bundle_kind`, in the Container group). An item with none is the jaba's, so `jaba_amarrada.tres` needs no change.
- The open structure's scene names its kind and its look as exports. `nevera_abierta.tscn` reuses `jaba_abierta.gd`.
- Everything that read the standard tuning for a bundle now reads that bundle's kind:
  - opening (what it leaves);
  - the inventory's spoil clock (its pace);
  - the strip's refusal line;
  - a lost raft's salvage (what lies beside the loose stacks).
- The content check holds a kind and its item to each other: the bundle item is the item that names the kind, the open recipe and left item exist, stacks are 1 to 8 (the wire's limit), the pace is 0 or above, and the words are in the HUD text.

Rejected:
- **A list of tuning paths in code.** Every new kind would need a script edit.
- **A `resources/bundles/` folder.** The catalog's check refuses unknown folders.
- **The numbers on the item itself.** That splits the jaba's numbers between two files and leaves the open structure no way to find its kind.

### D3. The cooler's numbers

| | Jaba | Cooler | Why the cooler's |
| --- | --- | --- | --- |
| Stacks | 4 | 4 | The same wire limit, card and ground look. What a cooler adds is a lid and shade, not room. |
| Set down | 3 s, cloth + rope | 1 s, the empty cooler | Putting a cooler down and lifting its lid. |
| Tie / close hold | 2 s | 1 s | A lid is quicker than four knots. It is still a hold, so a slip of the button does not close it. |
| Open use | 1.5 s | 1 s | |
| Leaves | the cloth (the rope is spent) | the empty cooler | It is used again and again for free. Its cost is its weight and that there is one. |
| Weight | 0.3 + contents | 2 + contents | A tarp and an inner tube weigh 2. |
| Spoil factor, closed | 1 | 0.5 | DST's half (the Ice Box and the Insulated Pack halve; "Spoilage"). Not 0: stopping time is too much for a box with no ice, and the jaba's 1 already says a seal alone keeps thieves out, not time. |
| Refused | keepsakes, secret items, bundles | the same | |
| Floats | yes | yes, empty or closed | A plastic cooler floats. |

A raw fish (900 s, a day and a quarter of the 720 s day) keeps 1,800 s in a closed cooler, two and a half days. Cooked food (1,800 s) keeps 3,600 s, five days.

### D4. Food on an open bundle turns at the carried pace

The stacks lying in an open bundle or an open cooler now turn on the host's clock at pace 1. Until now a spread rag held fish fresh for a whole stay, a free larder.

The open cooler turns at pace 1 too, not its closed 0.5: with the lid up nothing is kept cool, and closing is what the cooler is for. Once tied or closed, a bundle turns at its kind's pace. One rule covers both kinds and lives in the shared script.

The stacks still lie outside any inventory: no thief takes them, and they stay behind when the party sails. One stack's clock (`Spoilage.advance`) is now shared by the inventory and the open structure.

### D5. Opening leaves the empty cooler

When the last stack is out, the empty cooler is left in the slot, as the jaba leaves its cloth. To add a stack to a closed cooler, the player opens it, sets it down, puts the stacks back and closes it. That is the jaba's loop, minus the rope.

A lost raft's salvage lays a closed cooler's stacks loose with the empty cooler beside them, as it lays a jaba's with its cloth.

### D6. Where it lies: the tour boat, the maze look only

The tour boat's loot gains one row:

- one `nevera`, one a cell, within 3 cells, group `lancha`;
- `laid_last`, so the starters (the skiff) and every other point and pick-up stay where they were;
- `own_dice` (new): rows laid last share one dice stream in placing order, and the tour boat is placed before the hideout, so on the shared dice the cooler's row took the draws the hideout's stash used to get and moved the stash on 36 of 40 seeds. A row on its own dice is laid after every shared one, from a seed made of the island's pick-up seed, its POI's id and its place in the loot (`PoiPlacer.own_dice`, `IslandSeeds.row_seed`: SHA-256 like every generation seed, never the engine's hash); it moved the stash on none. The content check refuses own dice on a row not laid last.

The river mouth's passenger launch (`lancha_de_pasaje`) carries locals, not tourists, and the docs give the cooler to the tourist boat, so it lays none. The cooler is found on about two mangrove keys in three, and at most once a run: no chain is offered twice (`el-reparto`).

The cooler lies empty. Its line says that somebody even took the ice: the joke is on scarcity, where nothing is left behind. It is not on the tourists, who left; the boat's text already says the life vests stayed and the tourists did not. Nobody is dead or missing.

### D7. A structure names its take-down verb

`RecipeData.dismantle_prompt_id`: empty keeps "Desarmar"; the open cooler's recipe names `pick_up` ("Recoger"/"Pick up"). "Desarmar Nevera" would read as breaking the cooler. Only the word changes: the hold, the return and when it is offered stay the same.

The ground recipe's own verb is `nevera_open` ("Abrir"/"Open"), and its name is "Nevera", so the prompt reads "Abrir Nevera". That is the same verb as the closed cooler's use: whatever is inside comes to the player's hands, and an empty one goes on the ground to be filled.

### D8. Words

- **Items:**
  - *Nevera vacía* / *Empty cooler* (`nevera`): the lid up on its icon.
  - *Nevera cerrada* / *Closed cooler* (`nevera_cerrada`): its latch down on its icon.
  - Both have the count noun "nevera" / "cooler".
  - The two names say whether anything is inside. The item card lists what is inside, as for the jaba.
- **Descriptions:** Spanish first, in the narrator's Cuban voice with light contractions (pa', na'). The closed one answers the jaba's line ("el trapo no es nevera"): this one is.
- **Prompts:**
  - "Meter en la nevera:" / "Put in the cooler:";
  - "Cerrar" + "la nevera" / "Close" + "the cooler";
  - "Abrir" / "Open";
  - the refusal "No te cabe na' de lo que hay en la nevera." / "Nothing in the cooler fits on you.".
- **Trade:** a trader values the empty cooler at its category's price. The closed one is worth nothing to anyone, like the jaba: nobody buys a sealed box.

### D9. Co-op and solo

- **Host.** Everything happens on the host: putting, closing, opening and the spoil clock.
- **The open cooler.** It is a placed structure, made from its scene on every peer and synced by `count` as the open bundle is. A client's prompt reads its kind from the same scene export, so it shows what the host will do.
- **The closed cooler.** It travels in the inventory's wire form as any bundle (at most 8 stacks).
- **Solo.** Nothing needs a teammate: one offline player does every step.

### D10. The run bot

The bot never ties a bundle, and it picks up only items it needs or names, so it never takes the cooler. The new row changes the maze mangrove's island text, so every run through that look re-rolls its load-time dice (plants, buried caches). Bands are measured paired (main against this change, the same seeds): the shipped journey for careful and four players, and the mangrove heading.

### D11. Measures

- **Where it lies.** On island 3 of the maze look, over run seeds 1–40, the cooler lies on land within 3 cells of the tour boat on every seed. With and without its row the island is accepted on the same attempt with every POI, the skiff's starter, every route and every other pick-up, the hideout's stash among them, in the same cells. On the shared late dice the row moved the stash on 36 of 40 seeds; on its own dice, on none.
- **Bands.** Main (f5abab82) against this change, the same seeds. Main's side is `el-diario-y-el-sobre`'s change side, the same tree.

| Lane | Wins, main → this |
| --- | --- |
| Shipped journey, careful, seeds 1–20 | 10 → 9 of 20 |
| Shipped journey, four players, seeds 1–10 | 5 → 4 of 10 |
| Heading the mangrove, careful, seeds 1–40 | 22 → 20 of 40 |
| Heading the mangrove, four players, seeds 1–20 | 9 → 6 of 20 |

- Every run that skips the mangrove is the same to the second (17 of 17). Every run through the maze look is a new sample: the cooler's row changes the island's text, so the dice seeded from it at load (plants, buried caches) roll anew, and the runs part ways on later islands (`el-escondite`'s lesson). The bot never takes the cooler, ties no bundle and lays no food on a rag.
- On the mangrove lanes 6 paired runs turned to losses and 1 to a win; across the four lanes, losses to thirst went 22 → 26 and to hunger 6 → 8. A sign test on those 7 pairs gives p ≈ 0.13, so this reads as the re-roll, not the cooler. Both shipped lanes are inside their targets, so nothing was tuned. The mangrove's four-player lane is noted for the rebalance.

## Reference games

- **Shattered Pixel Dungeon:**
  - What it does:
    - `items/bags/Bag.java` is a container that is one item in the backpack (`canHold`, `capacity`) and is `unique`.
    - `actors/mobs/Thief.java` `steal` takes `Belongings.randomUnequipped()`, a random entry of `backpack.items`, and skips `unique` items. So neither a bag nor what is inside it is stolen.
    - `actors/buffs/Frost.java` and `Burning.java` also pick only from `backpack.items`, so what lies in a bag is safe from freezing and fire.
  - Borrowed: the container is one unit to thieves and hazards, and what is inside is out of their reach.
  - Rejected:
    - bags that hold one class of item (`PotionBandolier`, `ScrollHolder` `canHold`); the cooler takes anything but keepsakes and secret items;
    - bags that never leave the hero; ours changes hands whole and floats.
- **DCSS:**
  - What it does: `corpse.cc` `rot_corpses` and `_maybe_rot_corpse` count each corpse's freshness down by the elapsed time. salpreso already borrowed that per-item clock.
  - DCSS has no containers and nothing that slows rot, so there is nothing more to borrow.
- **Brogue CE:**
  - What it does: in `Items.c` (`eat`), food never spoils, and the pack is one list with no containers.
  - Nothing to borrow.
- **Don't Starve Together** (wiki pages "Spoilage" and "Insulated Pack/DST"):
  - What it does: containers multiply the spoil rate. The Ice Box and the Insulated Pack halve it; bundled supplies stop it entirely.
  - Borrowed: the half rate, in a carried container.
  - Rejected:
    - the Insulated Pack's body slot (worn in the chest slot, never put in a chest); ours is one bag slot;
    - stopping spoilage entirely (bundling), for the reason in D3;
    - the Ice Box as a structure that stays where it is built; our camps are left behind every island.

## Risks / Trade-offs

- **[The island text changes]** Every maze mangrove's plants and buried caches move. → Accepted, as with el-escondite; the bands are measured paired.
- **[A row that fits nowhere]** `laid_last` lays what fits and never fails, so a crowded boat could lay no cooler. → Measured over seeds 1–40 (D11). A test holds that every one lays it.
- **[Late rows still share the ground]** Own dice keep the cooler from taking the stash's draws, not its cells: a wide shared row laid last near the boat (the feathers test's fixture) can still push the cooler, which goes down after it. → Accepted; the shipped rows leave it room on every seed measured.
- **[The open jaba changes]** A player who kept fish on a spread rag now sees them turn. → Intended; it was a free larder.
- **[One cooler a run]** A party that skips the mangrove, or reaches its river mouth, never finds one. → It is a find, not a staple. Set piece 1 can add a second source later.
