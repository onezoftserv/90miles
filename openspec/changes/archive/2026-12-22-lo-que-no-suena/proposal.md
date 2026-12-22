# lo-que-no-suena

## Why

The owner asked (2026-12-16) for a sound pass covering both levels (el-volumen) and the actions and creatures that still make no sound. An audit of every creature's "Sounds" group and the cue readers (`CreatureSounds`, `WorldSounds`, `RunSounds`) found these silent or borrowed:

- the sperm whale surfacing beside the raft (only its dive splashed), the remora clamping onto the hull, the boa rearing out of the garden, the resort's feral dogs (no sound at all), the mosquitoes and the jejenes biting;
- the iguana's bite tell borrowed the moray's rise;
- the jet-ski ran on the patrol boat's chug, though its hint says "you hear the jet-ski before you see it";
- the smugglers' go-fast boat came and went in silence;
- the stern line: a fish taking it waits a few seconds for a hand with no cue but a text line, and the line parting or a fish landed were silent.

Left out on purpose, because open PRs build them: the generator (PR 313), the pajarito and pájaro bobo (PR 314), the rats (PR 316), the machete and pliers (PR 318).

## What changes

- **8 generated one-shots and 1 loop** in `tools/audio/sounds.json`, rendered by `tools/audio/sfx.py`: `whale_blow`, `remora_suck`, `snake_hiss`, `dog_growl`, `mosquito_whine`, `gofast_motor`, `line_bite`, `line_snap`, and the loop `jetski_motor`. Listed in `sound_bank.tres`, `mix.json` (levels set by `mix.py --apply`, under el-volumen's ceilings), both `License.txt` files and `assets/CREDITS.md`.
- **Creature data only** ("Sounds" group): the whale's BREATHE blows; the remora's CLING clamps; the boa's RISE hisses; the iguana's windup hisses (instead of the moray's rise); the feral dogs growl at GROWL and bark at DART; the mosquitoes' and jejenes' BITE whines.
- **`PatrolData.motor_sound_id`** (default `patrol_motor`): the jet-ski's is `jetski_motor`. `RunSounds` puts each patrol on its own motor loop, the loudest of each kind; the cutter stays on `patrol_motor`.
- **`WorldSounds`** plays `gofast_motor` from where the smugglers stand as they come ashore, put out, or leave for good while ashore; and, on the crossing this peer's player rides, `line_bite` as a fish takes the stern line, `line_snap` as the line parts and `hit_fish` as a fish is landed. Ids in `CreatureSoundTuning` ("Boats and lines").

Client-side sound only: no synced property, RPC, autoload or simulation change. No player-facing text.

## Solo

Every cue reads what one peer already holds, so one offline player hears all of them. `test_lo_que_no_suena_solo.gd` (creatures and the jet-ski, through the shell), `test_lo_que_no_suena_line_solo.gd` (the stern line on a raft crossing) and `test_lo_que_no_suena_lancha_solo.gd` (the go-fast boat, through the shell on a far island) run with exactly 1 player, offline.

## Calls made

1. **Generated, not recorded**, like every sound since la-bulla: own work, reproducible, swappable later.
2. **One hiss for the boa and the iguana.** Both rear and hiss; a player learns one sound for "step back".
3. **The remora's theft is not voiced.** `voice_serial` would also draw the stray dog's "¡JAU!" over it; the clamp is the warning, and the fish missing from the bag says the rest.
4. **No sound for the jellyfish bloom** as it drifts: it is out of sight until it covers the vessel, and the sting is already heard through each rider's hurt cue.
5. **The jet-ski gets its own loop, not a pitch on the boat's**, so the two can be heard at once; it stays on the effects bus like the other warning loops.
6. **A landed fish reuses `hit_fish`**: the bag's pickup follows it, so a new sound would say the same thing twice.
