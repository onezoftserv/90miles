# Proposal: la-onda-corta

## Why

`docs/ISLANDS.md` §5 puts three things in the rocky key's radio cave: "El loco de la radio; radio fragments; a car battery". `docs/ITEMS.md` says what joins them: "Radio (dead): Nothing until a battery; then the radio fragments", "Car battery: Powers the radio", and `docs/CHARACTERS.md` makes El Loco the source of the *Radio fragments* texts. `la-piedra` built the cave and El Loco, and `el-concurso` let his radio catch one Miami contest some nights, "batteries or none". But the radio itself still does nothing, no battery lies in the cave, and the key's "Not yet" line and `TASKS.md` still list the radio fragments and the car battery. The car battery was the companions thread's, and that thread closed without it, so it falls to the rocky key.

The radio is the one place in the game where both shores talk: the official station in formal Spanish and the Miami stations in the street's. That is the game's political voice, and the lore research (`docs/LORE.md`, the `balsero-lore` change) already planned three *onda corta* broadcasts for it.

## What Changes

- **The cave's battery.** Every rocky key, in both its looks, holds a truck battery in the radio cave. It is the existing heavy find `wreck_battery`, carried as any heavy find is: dragged slowly by one player, walked at full speed by two. It lies two tiles from the radio, so it does not power it where it lies.
- **El Loco's radio.** The radio in the cave mouth becomes a fitting, `Radio_cueva_de_la_radio`. It is powered while a battery lies within a tile and a half of it, carried there or set down. Holding interact 3 s tunes it. A powered radio catches the next broadcast, which every player within 8 tiles reads on the note label. The first time a player hears it in the stay (the rocky key comes at most once a run) they gain 10 Ánimo, as a found text's first reading gives. After a broadcast the radio only hisses for an hour of clock (30 s). Unpowered, hissing, or with nothing left to catch, a tune says why to the one who held it. While the Miami contest is on the air, the radio is the contest's, and tuning is not offered.
- **El Loco's quip.** The first time in the stay the battery reaches the radio, El Loco crows that he was never crazy, only out of battery (his talk already says "Loco no: informa'o").
- **The broadcasts.** Four handwritten broadcasts from generic stations only, in the order the run seed starts:
  - the official station's sports news and its *abandonos*, in formal Spanish;
  - a Miami call-in where a caller remembers the August 1994 rumor;
  - the Miami fishing report on the Gulf Stream (2 to 4.5 knots, always north: "aim lower");
  - a caller's dedication from Hialeah to her aunt in Regla.
  Spanish first in the Cuban voice, with the English keeping the slang and a soft version where it swears.
- **Its sound.** A short generated one-shot, `radio_sintonia` (static, a whistle and a murmur), plays for each player who hears a broadcast.
- **The run bot.** No rule. It never carries a heavy find or tunes the radio.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `island-generation`: ADDED "The radio cave's battery" (a POI's radio lays its battery through the heavy-finds keeper, the same on every peer) and "El Loco's radio" (power, tuning, the broadcasts, the hiss, the lines, the contest's hours, El Loco's quip).
- `coop-networking`: ADDED "El Loco's radio on every peer": the host decides every tune; listeners, lines and the quip are told only to the peers they are for; a joiner is sent nothing.
- `content-data`: ADDED "Radio data" (`RadioData` on a POI, its broadcasts as `TextEntryData`, its content check).
- `npcs-dialogue`: MODIFIED "Found texts": a text heard at a fitting (the radio's broadcasts) is no item and opens no panel, but its first hearing gives the same 10 Ánimo once per player.
- `audio`: ADDED "The radio tuning in" (the one-shot each listener hears).

## Impact

- Code:
  - New `RadioData` (a `DataPart`, `PoiData.radio`).
  - New `RadioSet` (the fitting, an `Interactable`), which `PoiFittings.furnish` stands.
  - `HeavyLoads`: lays a POI radio's battery on every peer after its rolled finds and before the raft's cargo (`poi_finds`, `battery_cell`).
  - `ContentValidator`: checks a POI's radio.
- Data:
  - `pois/cueva_de_la_radio.tres`: its radio and four broadcasts.
  - `hud_text.tres`: the prompt `tune_radio`, its target and four lines.
  - `sound_bank.tres`: `radio_sintonia`.
  - `tools/audio/sounds.json`: its recipe; the generated `.wav` and its credit.
- Tests:
  - New: `test_la_onda_corta.gd` (the data and its check, the battery's cell, power, the order and the hiss), `test_la_onda_corta_solo.gd` (one offline player on a rocky key through the shell: drags the battery, tunes, hears, the Ánimo once, the hiss, the contest's hours) and `test_la_onda_corta_net.gd` (a client tunes and hears; a far player hears nothing; lines go only to the tuner).
  - Updated: the tests that pin the sound bank's ids and the tool's sound list, each with a dated comment.
- Docs: `docs/ISLANDS.md` §5, `docs/CHARACTERS.md` (El Loco, Radio fragments), `docs/ITEMS.md` (the car battery and the radio fragment rows), `TASKS.md`.
- No new autoload, no new art (the cave already draws the radio; its dial light is drawn in code), nothing in `backend/`.
