# Proposal: lo-que-flota

## Why

The fuel drum (`bidon`), the blackout lamp (`chismosa`) and the flare (`flare`) were built in wave 2 (`la-chismosa`, `bengala`) and are found only in buried caches. Both changes left the same open call (`la-chismosa` 5.3, `bengala` call 5): lay them on wrecks and the flotsam line once the island hashes were free to move. `TASKS.md` carries it as "lay bidón, chismosa and flare on wrecks and flotsam". A tour boat with no flares and a balsero's raft with no lamp read wrong, and a player who never digs never sees the gear that makes the night and the patrol playable.

## What Changes

- **The crossing's flotsam brings them.** `crossing_tuning.tres` appends `bidon`, `chismosa_seca` and `flare` to `flotsam_items`, each at weight 0.25 (a coconut is 1.0, the table was 10.5 and is now 11.25). The first twelve pieces keep their indexes, which the wire uses to name a piece. A rider takes them as any item: into the inventory, or the piece passes on when it is full.
- **The tour boat holds a flare.** `lancha_turistica` (the mangrove) lays one `flare` with its vests and tarps, within 3 tiles.
- **The empty raft holds a dry lamp.** `balsa_vacia` (the reef) lays one `chismosa_seca` with its planks and rope, within 4 tiles. A lamp at sea or on a wreck has burnt or spilled its kerosene, so it is the dry one, as in the caches.
- **The flotsam line sometimes holds a drum or a flare.** `flotsam_line` rolls a `bidon` and a `flare`, each at chance 0.25, on its sand within 6 tiles.
- **Laid once.** None of the new rows comes back after a squall, so a beach can't be farmed for fuel or flares.

## Solo

Works with exactly 1 player, offline: the lone rider takes each new piece at sea, and the finds lie on the island for whoever walks there. 1-player tests in `test_lo_que_flota_solo.gd`; the tables and the generated islands in `test_lo_que_flota.gd`.

## Capabilities

- Added: `crossing` ("Gear in the flotsam"), `island-generation` ("Wreck and flotsam finds").

## Impact

- Data: `crossing_tuning.tres` (`flotsam_items`, `flotsam_weights`), `pois/lancha_turistica.tres`, `pois/balsa_vacia.tres`, `pois/flotsam_line.tres`.
- Code: none.
- Island hashes: every island with the tour boat, the empty raft or the flotsam line generates differently from the same seed; crossing plans roll different pieces from the same seed.
- Balance: about 2 crossing pieces in 100 are each new item; one flare per mangrove, one dry lamp per reef, a drum or a flare on about a quarter of reef beaches each. Small on purpose: the difficulty task owns the numbers and can move the weights and chances.
