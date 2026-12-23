> v2. Not to be built before 1.5 is out (`docs/v2/new-content.md`, part 2). After `y-la-balsa`, whose seller, panel and coconuts it uses. By the plan's building order the first part of each of the six comes before the second part of any, so it goes after `lo guardao`. Written on 2026-12-22 against main at `8d7331fd`; check the file names again before starting.

## Why

`y-la-balsa` gives a reason to leave the raft behind. This is what comes of it. A boat brings the raft along in tow, but not one that somebody has. And whoever leaves with the dolphins, on a turtle, on the board or swimming lands with nothing, and has to build a raft from nothing or find another way off, on an island that lays wood for mending and not for building. So the other ways off are still a punishment. And a raft left on a beach is a story with no ending. This gives it the only one it can have here: somebody is selling it.

## What Changes

- **Leave a raft behind and the next island has a man with a sign**: *SE VENDE BALSA CON VELA. Un solo dueño, que salió apurao.* It is yours, with what you had fitted on it, as worn as if it had crossed. He says it did.
- **By any way across, in any run**, whoever had it: left on purpose, left with the clerk (it comes with a chain, as a gift) or left with this same man. He is there only when the party lands with no raft. A raft lost to a capture stays lost, as today.
- **Five coconuts, or things worth that**, in as many goes as it takes. What was in the locker is gone, and he swears it was like that.
- **It is only an offer.** The island's own place for a raft is free, and the wood is where it always is.
- **It is remembered**: the libreta, the last page, Ramón.
- **Solo:** the same, alone. **With friends**, everybody chips in.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `escape-routes`: ADDED "A raft left behind is for sale on the next island", "Buying your own raft", "A raft for sale and a run put down".
- `npcs-dialogue`: ADDED "The man with the sign".
- `coop-networking`: ADDED "The raft for sale on every peer".
- `endings-progression`: MODIFIED "The raft on the last page" (of `y-la-balsa`: a raft that was left and then seen for sale is told by its second half).
- `libreta`: ADDED "The raft for sale in the libreta".
- `art-pass`: ADDED "The raft on its side".

## Impact

- New: `scripts/crossing/balsa_dejada_keeper.gd` (made as `botella_keeper.gd` is), `scenes/world/balsa_en_venta.tscn` (the man, his sign, his lamp and the drawing), two sheets (the raft on its side with its chain; the sign up and folded), drawn already: `docs/v2/art/se-vende-balsa.md`.
- Changed: `scripts/levels/island_travel.gd` (what is left behind, before the peers are told), `scenes/shell/game_shell.gd` (attach), `scripts/crafting/vessel_lay.gd` (a raft as it was, not whole), `scripts/world/en_venta.gd` and `scenes/ui/venta_panel.gd` (a sale with no question), `scripts/run/run_snapshot.gd`, `run_save.gd`, `run_save_keeper.gd`, `party_save_keeper.gd` and `resources/run_save_tuning.tres`, `scripts/run/libreta_keeper.gd`, `resources/npcs/el_vendedor.tres`, `resources/dialogue/balsa.tres` and `ramon_talk.tres`, `resources/raft_holder_tuning.tres`, `tools/art/structure_sheets.json`. The place of his words and of his prompt go by the field that `y-la-balsa` gives them.
- Documents: `docs/GAME_DESIGN.md`, `docs/CHARACTERS.md`, `docs/ISLANDS.md`, `docs/CONTENT_MANIFEST.md`.
- About 800 lines: 270 of code, 100 of data and words, 330 of tests, 100 of documents.
- Nothing is dealt from the run's number, so no seed changes and the series is not raised. In the daily and with a clave it is the same for everybody who leaves a raft.
