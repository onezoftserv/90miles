# lo-que-no-suena design

## D1. Data where it can be

Six of the gaps are a creature turning to a state its brain already syncs (`state_id`) or starting a windup: `CreatureData.state_sound_ids` and `windup_sound_id` cover them, so no script changes for those.

## D2. The jet-ski's loop

`RunSounds._step_patrol` sums every patrol's `PatrolSwell.level` into the loudest per motor id. `patrol_motor` keeps its rule (the louder of the island's boats and the cutter, panned to the cutter's side while it is the louder). Every other motor id heard this run is asked for its loudest level each frame, 0 once none is near, so it fades out with the loop's own fade.

## D3. The go-fast boat

`WorldSounds` keeps, for each standing NPC with `SmugglersData`, whether it was ashore and where it stands. A change of `SmugglersKeeper.is_ashore` (which every peer holds from the host's word) plays `gofast_motor` placed there; a figure that goes while it was ashore (paid, or done robbing) plays it from its last place. The first look only seeds.

## D4. The stern line

`Crossing.troll` is in the play state every peer holds. `WorldSounds` keeps the crossing ridden, the line's state and its `outcome_at_s`: turning to BITE plays `line_bite`; a new `outcome_at_s` plays `line_snap` for SNAPPED and `hit_fish` for LANDED (nothing for GOT_AWAY: the fish just goes). Not placed: the stern is a step away.

## Reference games

- **Shattered Pixel Dungeon** (`Mob.java` `notice()` and each mob's `Sample.INSTANCE.play` in `attackProc`): a creature's alert and attack each have a sound. Borrowed: the tell (rear, growl, clamp) is voiced, not only the hit.
- **Brogue CE**: no audio; its monsters' "flavor" text on noticing (`monsterText` in `Monsters.c`) plays the role of a tell. Rejected as a model for sound; our tells are drawn and now heard.
- **DCSS** (`crawl-ref/source/noise.h`, `noisy()`): noise is a gameplay event monsters hear. Rejected here: these cues never feed the stealth noise (`StepNoise`).
- **Don't Starve Together** (wiki pages "Hound", "Mosquito", "Ocean Fishing"): hounds growl before they attack, mosquitoes whine as they come, and a fish on the line has its own cue. Borrowed as ideas: a pack growls, an insect whines, a bite on the line is heard.
