# Proposal: la-jauria

## Why

`docs/BESTIARY.md` row 28 lists the feral dogs (*perros jíbaros*) of the storm key: a pack of 3–5 on land that hunts at night, steals meat and bites for 6, scared off by fire and calmed by a Músico's song ("somebody's dogs from a boat that never came back"). `docs/ISLANDS.md` puts them at the storm key's abandoned resort, and `el-hotel` built the resort and left them for their own change. Today the resort's dangers are the hurricane, the lightning and the raw pool water, and the generator shed's drums and fuel lie there for the taking, so the almendrón's drums cost nothing. No creature in the game hunts as a pack on land: the crabs steal and pinch, the raid marches, and the barracuda school darts only in water.

## What Changes

- **The feral dog as data.** A new creature file `creatures/perro_jibaro.tres` (category LAND, a new behaviour PACK_HUNT): 15 health, a 6-health bite (the cause `perro_jibaro`), 5 tiles a second (faster than a walk, slower than a run), a sight of 8 tiles, a 0.6 s crouch before each dart (the tell), 1.5 s backing off after a bite, 2–3.5 s of circling between darts, and a leash of 20 tiles. Each dog bites at most 3 times between two dawns. The pack breaks once 2 of them have died on the island. It drops nothing of its own; meat it holds falls where it dies.
- **A pack machine** `PackHunt` (`game/scripts/ai/pack_hunt.gd`), whose numbers are the file's:
  - **The den by day.** Each dog lies at its post by the generator shed. A player within 5 tiles of its den is growled at. One who comes within 2.5 tiles is driven off: the dogs nearby hunt them until they are 5 tiles out.
  - **The night hunt.** From nightfall to dawn the dogs prowl within 16 tiles of their den. A dog that sees a player within 8 tiles who is not sheltered calls the pack. The pack circles the player 3.5 tiles out and darts one dog at a time: the dog crouches, runs in, bites and backs off. Of several players, the pack goes for the one with the fewest teammates near.
  - **What stops them.** A dog never steps into water, a fire's or a lamp's light, or the ring round a beached raft. A hunted player who reaches one ends the hunt: the dogs give up (the tell), go home and rest 30 s. A downed, captive or taken player is left alone.
  - **Meat.** Meat lying on the ground within sight is fetched and eaten where it lies. A darting dog takes meat a player holds in hand instead of biting, and a player can hand meat to a dog within reach. A dog that eats lies over it for 45 s, and the dogs of its pack that are near lie down round it.
  - **A Músico's song.** A dog within a playing song's radius of the Músico lies down while the song lasts and for 30 s after. This is a new counter trigger, SONG, so any creature can be calmed by data.
  - **A blow.** A dog struck while it crouches or darts, or at any other time, backs off. The pack turns on whoever struck it, unless that player is sheltered.
  - **A broken pack.** Once 2 dogs have died on the island, the rest keep to the den, cowed: they growl and never bite or hunt again. Every libreta gets a line for it.
  - **The hurricane.** While it blows, the dogs lie at the den.
- **Where they live.** A creature post rule, appended last so no other island's posts move, stands 3–5 dogs within 4 tiles of the generator shed, on scrub, dune or beach. Only the resort has the shed, so the family's storm key gets no pack: the bestiary's "the family on the key feeds them".
- **Seen and noted.** Its album sight line, codex text and hint, and its libreta note, whose perk marks the dog that crouches to spring. Breaking a pack writes a line in every libreta, once a run.
- **Drawn.** A sheet redrawn from the stray dog: a dark brindle coat and eyeshine, with idle, move, growl, crouch and den (lying) frames, mirrored by the synced facing. Eating and calm reuse the den frames.
- **The run bot** keeps clear of the den by day. When the pack hunts it, it waits in the shallows as it does for a raid. The novice does neither. A `RUNBOT dogs` line counts the pack's hunts and bites. The resort's bands are measured with the pack against without it (`--posts-off=perro_jibaro`).

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `creatures-ai`: the feral dog pack: the PACK_HUNT machine (den, growl, prowl, circle, crouch and dart, meat, song, blow, broken pack, hurricane), the SONG counter trigger, and the pack's posts at the resort.
- `art-pass`: the feral dog's frames.
- `ui-shell`: the feral dog's album line, codex text and libreta note.
- `libreta`: breaking a pack is a feat with a libreta line.

## Impact

- New: `resources/creatures/perro_jibaro.tres`, `scripts/ai/pack_hunt.gd`, the art (`assets/art/creatures/perro_jibaro.png` + `perro_jibaro_frames.tres`, its hand source and recipe row), tests `test_la_jauria.gd`, `test_la_jauria_solo.gd`, `test_la_jauria_net.gd`.
- Changed:
  - `scripts/data/creature_data.gd`: PACK_HUNT is appended to `Behavior`, plus a "Pack hunt" group of 6 fields.
  - `scripts/data/creature_counter_data.gd`: SONG is appended to `Trigger`.
  - `scripts/ai/creature_world.gd`: whether a song is heard at a point.
  - `resources/creature_posts.tres`: the dog row, last.
  - `resources/apuntes.tres` and `resources/feat_lines.tres`.
  - `assets/art/creatures/creature_art.tres` and the art tests' lists.
  - `tests/helpers/run_bot.gd` and the bot table.
  - Docs: `docs/BESTIARY.md`, `docs/ISLANDS.md`, `docs/CONTENT_MANIFEST.md`, `TASKS.md`.
- Enum order: PACK_HUNT goes after NEST_GUARD, where two open pull requests (#248, #249) also append. Whichever merges later renumbers its own entries and its `.tres` ints, and this change checks main's enum again before its pull request.
- Networking: nothing new. The brain runs on the host; position, facing, state and windup already reach every peer, and bites and stolen meat go through the meters' and inventories' existing sync.
- Sounds: none, since sounds belong to another thread. A hit falls back to the default hurt sound, and the growl and the bite wait for that thread.
- The resort gets harder at night and around the shed, so its run-bot bands are measured again.
