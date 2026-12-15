# Proposal: el-canal-68

## Why

The final approach's buoy (`la-boya`) has the Miami fisherman's channel painted on its mast: «PESCADOR. CANAL 68. SI TE VES BOTA'O, LLAMA», and under it «y el que no tenga radio, que grite duro». Nothing answers yet. The docs have waited for him since the first draft:

- `docs/ISLANDS.md`, the final approach's threats: "one last patrol (or the Miami fisherman, if you met him)"; its "Chain variants" row: the buoy, "the Miami fisherman's VHF channel is painted on it".
- `docs/ITEMS.md`: "VHF handset | Call the Miami fisherman once, far chains only".
- `docs/CHARACTERS.md`: "El pescador de Miami | Final chain, on a sport boat | Cuban-American who might pick you up for a fee, a favor, or free 'porque mi papá vino en el 94'".
- The crossing spec's scripted events: "lighthouse beam (final, if lit), Miami fisherman (final, if met)".
- `TASKS.md`, the buoy's follow-ups: "the buoy's lamp at night ... and the fisherman's VHF that would call him".

The buoy's mast also carries a dark lamp ("con el farol apaga'o"). `el-apagon` made a POI's fuelled light a data change (the resort's generator), so the lamp can burn too, and give a party with no radio its way to be seen.

## What Changes

- **The VHF handset** (`vhf`, an oddity): a hand radio wrapped in nylon under a mattress in the coast cay village's middle house (`el-caserio`), "68" taped on its back. Held 3 s, "Llamar" calls the fisherman, on a far or final island only (island 5 or 6: the storm key, the shipwreck, the last bar or the buoy); anywhere nearer the use is refused with "Pura estática...". The call spends the handset's one charge and sets the run flag `pescador_radio`; every player reads his answer.
- **The buoy's lamp** (the mast's *farol*): the mast now stands as a fitting, and its data names a fuelled lamp (the generator's data with its own words). A player with a fuel jug in hand holds interact 6 s at the mast to pour it in; lit, it burns till its fuel is gone (75 s a use of the jug, a full jug a whole night) and, at night, lights the deck. Without a jug in hand the mast's sign reads as before. The first moment it burns at night the host sets the run flag `pescador_farol`, and everyone reads that a boat far off flashed its lights three times.
- **The fisherman on the Strait**: when either flag is set, the final crossing's last patrol never comes. At the start of the Strait's last stretch the fisherman's boat comes alongside (a new crossing beat, `FISHERMAN`, appended) and tows the raft over 20 s of its 30 s, so the reef line comes 20 s sooner; he lets go short of it ("más cerca me cogen a mí") and asks nothing ("mi papá vino en el 94"). The opening's last page names him instead of the patrol. Every other crossing, and the Strait without the flags, is as before.
- **Generic pieces**: the condition `DISTANCE_BAND_IS` is built (the band of the island the party is on); a run flag set during play can carry a line every peer reads (`HudText.flag_lines`; not on a join); `GeneratorData` gets the words its prompts and lines are named after, whether it can be stopped, whether a start with a dry tank needs the fuel in hand, the run flag it sets burning at night, and its look (exhaust or not, where its lamp glows).
- **Run bot**: no rule (it never picks the radio up or pours a jug at the mast); `run_bot_table` gets `--flags=` to start runs with run flags, to measure the Strait with the fisherman.
- Docs: `docs/ITEMS.md` (the VHF), `docs/ISLANDS.md` (the buoy's lamp, the final approach's threats), `docs/CHARACTERS.md` (the fisherman, built as), `docs/CONTENT_MANIFEST.md`, `TASKS.md`.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `crossing`: the Miami fisherman on the Strait.
- `crafting-inventory`: the VHF handset; a use only far from Cuba.
- `island-generation`: the buoy's lamp; the radio in the village.
- `content-data`: `DISTANCE_BAND_IS`, flag lines, the generator's words and switches, the Strait's fisherman data, the content checks.
- `coop-networking`: flag lines on every peer; the lamp and the fisherman's beat on every peer.

## Impact

- Data: `items/vhf.tres` (new) and its icon; `pois/mastil_de_la_boya.tres` (stands, its lamp, its description); `islands/variants/coast_cay_caserio.tres` (the radio's glyph); `estrecho_tuning.tres` (the fisherman); `hud_text.tres` (prompts, lines, flag lines, the refusal); `assets/art/structures/decor_art.tres` (the mast's empty decor look).
- Code: `ConditionCheck` (DISTANCE_BAND_IS), `IslandTravel.distance_band`; `HudText.flag_lines`, `CoopSession` (a flag's line on every peer); `GeneratorData`, `Generator`; `CrossingBeat` (FISHERMAN), `EstrechoPass`, `EstrechoTuning`, `Crossing`, the crossing HUD; the inventory strip's refusal; `ContentValidator`; `run_bot_table` (`--flags=`).
- Tests: data and checks, the condition, the radio, the lamp and the flag, the Strait's plan and lines; one player through the shell; a host, a client and a joiner.
- The buoy's island text gains a `poi` line for the mast (its hash changes; nothing it draws does).
