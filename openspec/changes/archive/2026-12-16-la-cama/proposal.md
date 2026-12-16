# Proposal: la-cama

## Why

`docs/ISLANDS.md` §7 puts a bed in the storm key's family house: "a bed (costs a day, restores everything)". `el-ciclon` built the house as the key's roofed shelter, where a night needs no fire, and `TASKS.md` still lists "the family's bed" as the storm key's last follow-up. The house's data already says it has a bed (`PoiData.Feature.BED`), but nothing reads it. A player who lives through the hurricane has no way to spend the family's hospitality, and the only full rest in the game is a night's energy.

## What Changes

- **A bed is data.** `BedData` (`game/scripts/data/bed_data.gd`, a data part like a POI's generator) names a bed's day, its hold and its flag. `PoiData.bed` holds one (none by default), and the family's house file holds its bed. Adding a bed to another POI is a data change.
- **The fitting.** On every peer, `PoiFittings` stands a `Bed` (`Bed_<poi id>`, an `Interactable`) on the cell of a POI that names a bed: the family's house's middle cell, under its roof. It is drawn as a cot under a mosquito net, and the net is down while anyone sleeps in it. The resort's hotel has no house and no bed.
- **A day in the bed** (`RestKeeper`, a new rest state `BED`):
  - A player holds interact on the bed for 1 s ("Acostarse en la cama de la familia") at any hour. The host lies them down unless the island's hurricane is warned or blowing (a line of its own), a raid or a patrol's squad is under way, or their thirst is empty (the night's lines).
  - Any number of players can lie in it.
  - They sleep until they have slept a whole day in it: 720 s on the clock, so they get up at the same hour the next day. The seconds slept in it add up over the stay, as a night's do.
  - While they lie in it, the family looks after them: thirst and hunger do not fall, and an empty meter does no harm.
  - They wake on their own press, on a hit, or with every sleeper when a raid is warned or a squad lands. Dawn does not get them up.
- **Everything restored.** After a whole day in the bed, the host sets that player's health to its maximum and their thirst, hunger and energy to full, their morale to its ceiling and their heat to 0. Every status and course on their body ends: bleeding, burning, poison, paralysis, slowness, stings, sunburn, visions, soaking, sunstroke and the raw-water sickness. The waking line says so. Grief, keepsakes, the maximum health and items are untouched.
- **What it costs.** A day: it runs on the island's one clock and passes for everyone, with the trade wind after the storm, the tide and the dawn refills. A bed sleeper's day goes faster only while every living player on the island sleeps: in the bed or a night's sleep, at the night's pace (6×). A lone player's day in the bed takes 2 real minutes.
- **Rosita.** After the storm she offers the bed, and once a player has slept a day in it she asks the party to stay ("Quédense..."). These are lines only: staying is not an ending.
- **Run bot.** After the hurricane, a careful bot whose health, thirst, hunger or energy is low sleeps a day in the bed before it puts to sea. The novice never does.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `content-data`: ADDED "Bed data": a POI's bed, its numbers and its flag, and what the content check reports.
- `survival-meters`: ADDED "A day in the family's bed": who lies down and when, the day, being cared for, waking, and what is restored.
- `weather-daynight`: MODIFIED "The night goes faster while the party sleeps": a player asleep in a bed counts as asleep, at any hour.
- `coop-networking`: MODIFIED "Rest on every peer": the host tells every peer about the bed state, and a client's hold on the bed lies its player down through the host.
- `island-generation`: ADDED "A bed in a house": a POI whose data names a bed stands one on its cell; the family's house does, and the hotel does not.
- `npcs-dialogue`: ADDED "Rosita and the bed": her offer after the storm and her line after a day in it.

## Impact

- Code:
  - New: `scripts/data/bed_data.gd` and `scenes/levels/bed.gd`.
  - Changed: `PoiData.bed`, `PoiFittings.furnish`, `RestKeeper` (state `BED`, its notes and lines), `MeterContext.cared_for` and `SurvivalMeters` (holding thirst and hunger, `restore_all`), and the player body building the context.
- Data: `pois/casa_de_la_familia.tres` (its bed), `hud_text.tres` (prompt, refusal, title, waking lines), `rosita_talk.tres`.
- Art: own-work `cama_familia.png` (the cot, net up and net down), its frames, both `License.txt` and `docs/ASSETS.md`.
- Run bot: a storm key bed rule (`tests/helpers/run_bot.gd`).
- Tests:
  - New: `test_la_cama.gd` (data and the keeper's rules), `test_la_cama_solo.gd` (one offline player through the shell) and `test_la_cama_net.gd` (host and client, a joiner).
  - Existing rest, storm key and fitting tests, updated where they count states or fittings.
- Docs: `docs/ISLANDS.md` (the storm key's "Built as" and "Not yet"), `TASKS.md`.
- No new autoload and nothing in `backend/`.
