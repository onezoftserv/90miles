# Design: la-onda-corta

## Context

See proposal.md for why. The pieces this builds on:

- **The radio cave** (`pois/cueva_de_la_radio.tres`, `la-piedra`). A standing POI on every rocky key, in both looks (the colony and the quarry, `la-cantera`), guaranteed by the chain. Its cell is the cave mouth. Its art (`cueva_radio.png`, 48×32) already draws a radio on a crate there, with its dial. It holds a rope and a cloth within 2 tiles. El Loco (`npcs/el_loco.tres`) stands there on every rocky key; his talk (`dialogue/el_loco_talk.tres`) reads Radio Bemba as news and jokes that the radio has had no batteries since the nineties.
- **The contest** (`el-concurso`). `ConcursoKeeper` stands a `ConcursoRadio` on the cave's cell on half the stays (its own dice). The show airs 21:00–01:00 for 150 s, "batteries or none". While it is on the air its radio (priority 1) is offered to a player carrying the VHF. `ConcursoView` draws a dial glow 1 px left of and 3 px above the cell's centre.
- **Heavy finds** (`lo-pesao`, `HeavyLoads`, `heavy_loads.tres`). The truck battery `wreck_battery` is one of three rows: weight 2, a lone carrier at 0.35 of their speed, two at full speed. One find left beside the raft rides to the next island (`raft_cargo` 1). Yoyo the boatman takes it as a part worth 2 (`npc_boatman_yoyo.tres`). `HeavyLoads.furnish` runs on every peer for every island. `setup` adds the rolled finds by `_add` with no message (reefs only), then the host lays the raft's cargo by `lay`, which tells the clients by index (`receive_load`). `loads_near(at, item_id, radius_px)` answers "is the part here". A find is a `Node2D` with no collision.
- **POI fittings** (`PoiFittings.furnish`). They run on every peer, in POI-id order, at the same path, from the POI's data: `Well_`, `Lookout_`, `HoleDive_`, `Generator_`, `Bed_`. `SandbarIsland.furnish` calls them before `HeavyLoads.furnish`.
- **Found texts.** `TextData` (an item) holds `TextEntryData` parts: id, heading and body in both languages, soft versions, conditions. Only `nota_llegaste_tarde` exists, shown through `NoteLabel.show_in`. The bottle notes keep their words in `bottle_tuning.tres`, with no `TextData`. Every item needs a 16×16 icon with a unique silhouette (`test_item_icons`).
- **Ánimo.** `SurvivalMeters.add(Meter.MORALE, amount, cause)` on the host. The meters reach clients as every meter does.
- **Sounds.** Generated one-shots come from `tools/audio/sounds.json` through `sfx.py` into `game/assets/audio/sfx/`, with a `sound_bank.tres` row. Tests pin the bank's ids and the tool's list. `AudioManager.play_sfx(id)` plays one on this peer.

## Goals / Non-Goals

**Goals:**

- The doc's cave: El Loco, his radio, a battery, and the radio fragments, joined as the docs say.
- One small act to find and do (the battery is right there and the radio says so). The payoff: the game's two-shore voice, and 10 Ánimo once.
- Every number, word and broadcast in data, on the POI, so a later radio (a wreck's, a village's) is a data change.

**Non-Goals:**

- A portable radio item (`docs/ITEMS.md` "Radio (dead)") or the GPS with the car battery: inventory oddities for later.
- Charging Yunior's phone at the cave (ISLANDS §5 "charger for Yunior's phone (50%)"). `los-encargos` gave his phone the solar charger errand, and a second, easier charge on the rocky key would empty that errand. This change leaves the cave's battery to the radio and to Yoyo.
- A real forecast in a broadcast. The fishing report's Gulf Stream is the Strait's own (always north), but no broadcast reads the run's plan.
- Persisting heard broadcasts across runs.
- The feathers (the rocky key's next change).

## Decisions

**D1. The cave's battery is the truck battery.**
- `docs/ITEMS.md` has "Car battery" (powers the radio, heavy) and the game has `wreck_battery` ("Batería de camión", heavy, a wreck find). They are one thing: a lead battery too heavy to pocket.
- A second item would bring a near-identical row, an icon, a silhouette, and a name players could not tell apart.
- Reusing it keeps a real choice: the battery that runs the radio is also a part for Yoyo's boat, worth 2, and can ride the raft to him.
- **Alternative rejected:** a new `car_battery` item. It costs an icon and an item for no new play. The ITEMS row now says the cave's battery is the truck battery.

**D2. Where it lies, and who lays it.**
- `RadioData.battery_tiles` (2) and `battery_id` name it. `HeavyLoads.furnish` asks `poi_finds(built)`: for each standing POI with a radio and a battery distance, one find on `battery_cell(built, poi_cell, tiles)`:
  - cells reachable on foot from the first landing cell (`walk_distances_from`);
  - not a standing cell (`_standing_cells`: pick-ups, decor, signs, spawns, the raft site);
  - at exactly that Chebyshev distance from the POI's cell, else the next one out, up to 3 more;
  - the nearest in a straight line, then the first in reading order.
- `setup` adds these with `_add` on every peer, right after the rolled finds and before the host lays the cargo. Their cells join the rolled finds' `avoid` list.
- **Why there:** finds are matched by index between host and clients (`receive_load`). If the host laid the battery with `lay` after the cargo, a client with no cargo would take the cargo's message at the battery's index. Laid in `setup` from the layout, every peer has it at the same index with nothing sent, as the rolled finds are.
- **Why not from the fitting:** `PoiFittings.furnish` runs before `HeavyLoads.furnish`, so the keeper does not exist yet.
- **Why 2 tiles:** that is still "in the cave" (its pick-ups lie within 2), but outside the 1.5-tile reach. It never powers the radio where it lies, and the drag is short: a step to find, not a chore.

**D3. Power by nearness.**
- `RadioSet.powered()`: `HeavyLoads.of(session).loads_near(radio point, battery_id, power_tiles × 16)` is not empty, read on each peer from its own copy of the finds. Carried or set down, it counts. Take it away and the radio is dead again.
- No drain and no wire: the battery never runs down.
- **Borrowed:** Brogue CE's key altars. `keyOnTileAt` (`Items.c`) counts a key lying on the cell, or carried there by the player or a monster. `updateEnvironment` (`Time.c`) reverts a `TM_PROMOTES_WITHOUT_KEY` tile the turn its key leaves. The machine reads its key's presence, not an act of plugging in. DST's Winona's Generator: structures are powered by standing inside its circle, with no wires.
- **Rejected:** the generator's fuel drain (a dead battery is a second chore with no story), and a "connect" hold (one more prompt for the same step).

**D4. The fitting.**
- `RadioSet` extends `Interactable`. `PoiFittings` stands it as `Radio_<poi id>` on the POI's cell for a POI with `radio`, on every peer.
  - Prompt `tune_radio` ("Sintonizar" / "Tune", target "el radio" / "the radio"), hold `hold_s` (3), priority 0. El Loco's talk beside it (also 0) stays reachable: nearest wins.
  - `usable_by`: a player who can act (`NpcRole.can_act`, not captive, on the island) and not while the contest is on the air (`ConcursoKeeper.of(session).on_air()`). Then the contest's radio, at priority 1 on the same cell, is the only one offered.
- On the hold's end, the host decides, in order:
  1. not powered → `onda_corta_muerto` to the tuner;
  2. less than `between_s` (30) since the last broadcast → `onda_corta_ruido`;
  3. none left → `onda_corta_nada`;
  4. else the next broadcast plays (D5).
- **Why every refusal is a line:** the radio teaches its own rule. The dead line says the battery is in the cave.

**D5. Order and pace.**
- The broadcasts play in their list order from the run seed's start (`run_seed % size`; seed 0 starts at the first), each once a stay, skipping any whose conditions fail for the tuner.
- After one, the radio only hisses for an hour of clock (30 s). With all heard, it catches nothing more.
- **Borrowed:** SPD's region lore. `RegularLevel` drops the first page of the region's `Document` not yet found (`isPageFound`), at most one per floor (`LimitedDrops`), so the story comes in order and paced. DST's Ancient Mural: each one examined gives the next line of a sequence, so the order follows how many you have read, not which.
- **Rejected:** SPD's journal that keeps found pages across games (no save here; the run seed's start gives variety instead). The mural's loop: a fifth tune would repeat the first, and static says "that's all" better.
- **Why an hour:** a stay is a few minutes, so a party that lingers hears two or three. The hiss keeps a broadcast an event, not a menu.

**D6. Who hears, and the Ánimo.**
- Listeners are the session's players on the island, alive and within `hear_tiles` (8) of the radio, decided by the host at the moment it plays.
- Each reads the broadcast on the note label as "<station>: <words>" in their language (soft when they asked for it) and hears the sound.
- A listener not yet given it this stay gets `morale_first_hear` (10) through `meters.add(MORALE, 10, &"onda_corta")`. It is per stay because `el-reparto` deals the rocky key at most once a run.
- El Loco's quip goes to the listeners the first moment a battery powers the radio in the stay. The host checks in its physics step.
- **Borrowed:** DCSS `noisy()` (`shout.cc`): a sound's message reaches the player only within its loudness in grid distance. A broadcast reaches only who stands near.
- **Rejected:** its ambient noise and its loudness roll. One radius is enough and the tests can read it.

**D7. The words.**
- Four broadcasts, written for this change from `docs/LORE.md` (§1 the Florida Current's 2–4.5 knots, §2 the athletes' *abandono*, §4 the August 1994 rumor and the end of stopping departures) and the `balsero-lore` design's three planned *onda corta* entries, plus a dedication.
- The rules hold (LORE "Rules"):
  - generic stations only ("La emisora oficial", "Una emisora de Miami");
  - no real person, no quote, no brand or song;
  - the tugboat is never touched, and nothing jokes about the dead or missing;
  - general history only, never a specific incident.
- The official station keeps formal Spanish; callers and the fishing report talk Cuban-Miami, with contractions.
- The 1994 caller swears once, with a soft version.
- Bodies stay within 330 characters so the note label stays short.
- No year is named for the present (TASKS §11 keeps it open): "Yo vine después", not "thirty years later".
- The lines (`hud_text.tres`): `onda_corta_muerto`, `onda_corta_ruido`, `onda_corta_nada`, `onda_corta_viva` (El Loco's quip), the prompt and its target.

**D8. Network and solo.**
- The host keeps all the radio's state: played ids, the hiss clock, who got the Ánimo, the quip.
- RPCs from the host only (`authority`, `call_remote`, reliable):
  - `receive_broadcast(id)` to each listener's peer, which looks the id up in its own data;
  - `receive_line(key)` to the tuner's or the listeners' peers.
- The host shows its own player's copy directly.
- No join state: nothing a joiner sees depends on the past, except the dial, which each peer draws from its own battery copy.
- Solo: the host is the only peer; nothing is sent.

**D9. Data: the broadcasts live in the radio.**
- `RadioData` (a `DataPart`, `PoiData.radio`) holds the numbers, the sound id and `broadcasts: Array[TextEntryData]`, reusing the found text's entry.
- **Why not a `TextData` item:** a broadcast is heard at the radio and never carried. An item would need a 16×16 icon with a unique silhouette, a weight and a manifest line for a thing no player can hold. The bottle notes already keep found words in their tuning.
- The npcs-dialogue "Found texts" requirement says texts are items, so the spec delta modifies it openly: a heard text is no item and gives the same 10 once.
- **Content check:**
  - the battery is a heavy find (`HeavyTable.row_for`);
  - the numbers are positive;
  - the sound is in the bank;
  - at least one broadcast, ids unique, each with id, station and words in both languages.

**D10. Look and sound.**
- **Look:** `RadioSet._draw` puts a 2×1 pale green dial at `ConcursoView`'s dial offset while powered on this peer, and three rising wave pixels for 4 s after a broadcast this peer heard. It draws nothing while the contest is on the air, so the contest's glow shows alone. Drawing never changes the simulation.
- **Sound:** `radio_sintonia`, a new generated one-shot, about 1.3 s: static swept through a band-pass, a falling heterodyne whistle, then a murmur of filtered noise with a syllable tremolo. No speech, no tune. It plays on each listener's peer through `AudioManager.play_sfx`.

**D11. Run bot and bands.**
- No rule. The bot carries no heavy find and never tunes the radio. The battery has no collision, and the radio rolls no dice. So every bot run should be the same before and after.
- A short paired check confirms it:
  - heading the rocky key, careful 1–20 and four players 1–10;
  - the shipped journey, careful 1–20.
- Measured (2026-12-15, the cliff fire's tree against this one, the same seeds, logs `/tmp/onda_bands`):
  - heading the rocky key: careful 10 → 10 of 20, four players 5 → 5 of 10;
  - the shipped journey: careful 10 → 10 of 20.
  - All 50 pairs are the same run, with the same losses by cause; 30 rocky key stays; no script error in any log. Nothing tuned.
  - On this base (main with the shipwreck reef and the floating fuel drum) the shipped journey reads careful 50%, inside its band again (60% before those merged). Its four-player lane was not run on this base; the rocky key heading's four players read 50%.
  - Measured before the branch was rebased onto main's later merges (the run bot's fishing among them); the rebalance after this queue measures the shipped journey again.

## Risks / Trade-offs

- **The contest plays on a dead radio.** → As built and as its opening line says ("batteries or none"): the strong Miami signal is a set piece. The everyday stations need the battery. The radio is off for tuning while the show is on, so the two never overlap.
- **A layout with no cell for the battery.** → The rule widens to 5 tiles. A test builds both looks of the rocky key for run seeds 1–20 and finds a battery on every one.
- **The battery taken to Yoyo or onto the raft.** → Intended: the radio dies again. The choice is the player's.
- **Long broadcasts on the note label.** → Bodies are capped at 330 characters (a test). The label's time grows with the text.
- **Morale for free.** → Only 10, once per player per stay, as one found text gives. The hiss makes the rest flavour.
- **Tests pinning the sound bank or the tool's list.** → Re-pinned with a dated comment, as `el-concurso` did.

## Migration Plan

None: new data on one POI and new fittings. Saved runs do not exist.

## Open Questions

None.
