# Proposal: el-dron

## Why

`docs/ISLANDS.md` lists seventeen set pieces; set piece 9 is the drone: "Far chains, 10% | A US Coast Guard drone passes; wave (Miami fisherman odds ×2) or hide (nothing)". `balsero-lore` kept it as written ("`the_drone` is untouched (10%, far chains, Miami fisherman odds ×2)"), and `docs/CONTENT_MANIFEST.md` lists `the_drone` among the set pieces still to build. `el-canal-68` brought the Miami fisherman to the Strait for a party that called him on the village's VHF or lit the buoy's lamp, and left this follow-up in `TASKS.md`: "the drone (set piece 9: wave, "Miami fisherman odds ×2") and the radio contest (set piece 11) can set the same flags once built". `docs/LORE.md` §7 has the history behind it: rafters stranded on Bahamian cays were found from the air, and aircrews dropped water, food and once a radio.

## What Changes

- **The drone** (`set_pieces/the_drone.tres`): on a far or final island (the storm key, the shipwreck, the last bar, the buoy), 1 stay in 10 on dice of its own, a small drone comes buzzing 40 to 100 s after the landing. It flies in over one of the players on the island, circles above them for 18 s and flies off; everyone reads "¡Un dron de los guardacostas americanos! ¿Lo saludan o se esconden?".
- **The wave**: while the drone is within 9 tiles of a player who stands out in the open (on the island, under no roof and in no pit, not swimming), the interact prompt offers "Saludar al dron" when nothing nearer takes the button. Held 1.5 s, the drone sees it: it blinks green and dips, the host sets the run flag `pescador_dron`, and everyone reads "El dron les dio una vuelta encima y se fue pa'l norte. Esa noticia llega a Miami antes que ustedes." Only the first wave counts.
- **Hiding is nothing**: a player under a roof, in a pit, in the water, or who simply does not wave changes nothing; the drone flies off ("El dron se perdió pa'l norte"). It never calls a patrol.
- **The fisherman**: `pescador_dron` is the Strait's third fisherman flag, so a party the drone saw meets the Miami fisherman on the final crossing as the radio and the lamp bring him (`el-canal-68`).
- **Drawn and heard**: a hand-drawn quadcopter in the sky over its shadow on the ground, a blinking light that still shows at night, and a new buzz loop heard by distance and side.
- **Generic**: `SetPieceSites.fits(piece, chain)` reads a set piece's "Where" filters (chain families, chain ids, distance bands), which nothing read until now.
- **Run bot**: no rule (it never waves); runs with the drone and without it are measured as the same runs.
- Docs: `docs/ISLANDS.md` (set piece 9 built as), `docs/CHARACTERS.md` (the fisherman), `docs/CONTENT_MANIFEST.md`, `TASKS.md`.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `island-generation`: the drone over the far islands.
- `crossing`: the Miami fisherman's third flag.
- `content-data`: the drone's data; the set piece's "Where" filters read; the fisherman's flags and their lines.
- `coop-networking`: the drone on every peer.
- `audio`: the drone's buzz.

## Impact

- Data: `set_pieces/the_drone.tres` and `drone_tuning.tres` (new); `estrecho_tuning.tres` (a third flag); `hud_text.tres` (the prompt, two lines, the flag line); `sound_bank.tres` and `tools/audio` (the buzz); `assets/art/structures/dron.png` and its hand source.
- Code: `DroneKeeper`, `DroneFlight`, `DroneWave`, `DroneView`, `DroneTuning` (new, `game/scripts/world/`); `SetPieceSites.fits`; the island's furnish (`SandbarIsland`).
- Tests: data, dice, flight, the wave's rules and the flag (unit); one player through the shell on a far island; a host and a client, a client's wave and a joiner mid-pass.
- No island's rows, rolls or draws change: the drone has dice of its own and lays nothing.
