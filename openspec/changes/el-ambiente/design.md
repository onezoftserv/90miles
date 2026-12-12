# el-ambiente: design

## D1. Beds follow the hour and the weather (RunAmbience)

`RunAmbience.levels` gains `birds_day` and `rain`. Birds: island only, not in a squall; `birds_day_level` by day, `birds_edge_level` at dawn and dusk, 0 at night. Rain: `rain_level` in any squall weather, island or sea. The levels are on `SoundBank` beside the other ambience levels, and `RunSounds` already sets every key `levels` returns.

## D2. Music (DangerMusic)

`DangerMusicTuning` gains `calm_night_only`, `boss_id` and `boss_level`. The calm bed (`calm_id`, now `music_night`) is silenced unless it is night on an island when `calm_night_only` is set. While any boss's `BossBar.shown` is true for this peer, the boss stem plays at `boss_level` and the danger, patrol and calm stems are asked for 0. New threat keys: `HIDDEN_AMBUSH.RISE`, `PACK_SWARM.DART`, `TIGER_HUNT.CIRCLE`, `TIGER_HUNT.STRIKE`.

## D3. UI cues

Called where the animation starts, through `AudioManager.play_sfx`, on this peer only (each of these is the peer's own HUD): `ClockStrip` on a new day, `CraftList.highlight` and `StripSlot.set_selected` (not on the first showing after a bind), the refusal paths of `CraftList.choose` and `InventoryStrip` (`REFUSE_SOUND`). `SummaryScreen.show_summary` picks the landing or lost tune. The build's knocks are world sounds, so `CreatureSounds` places them as every `BuildPuff` appears, like the swing and the death puff.

## D4. The mix

`mix.py` measures each bank sound's file (loudest 50 ms RMS window, dBFS) and adds its `volume_db`. Tiers and targets are in `mix.json`. `--apply` rewrites only the `volume_db` lines of sounds outside their tolerance, to the target rounded to 0.5 dB, so it is idempotent. The compressor on Ambiente (threshold -22 dB, ratio 3, attack 8 ms, release 350 ms, sidechain Efectos) is added once by `AudioBuses.ensure()`.

## Reference games

- **Don't Starve Together** (wiki pages *Music*, *Day-Night Cycle*, *Rain*, *Bosses*; in our own words): each phase of the day has its own ambient sound, rain has its own loop that starts with the weather, bosses have their own music that replaces the normal danger music, and the start of a new day is marked by a short sound. Borrowed: all four. Rejected: per-season music sets (we have no seasons) and music that plays all day (ours is a calm stem at night only; the day belongs to the beds).
- **Shattered Pixel Dungeon** (`core/.../Assets.java` `Assets.Music`, with `SEWERS_BOSS`, `CAVES_BOSS` and the like; `levels/CavesLevel.java` and `levels/CityLevel.java` `playLevelMusic()`): one music track per region and a separate boss track, switched when the boss fight starts. Borrowed: the boss stem replacing the regular one. Rejected: a track per region (our islands are short; the beds carry the place).
- **DCSS** (`crawl-ref/docs/options_guide.txt`, `sound`): sound is an optional layer keyed to messages; it has no mix to borrow. **Brogue CE**: no sound. Nothing borrowed from either.
- Mixing: the tier-and-target approach (each class of sound at a fixed loudness, sidechain ducking of beds under effects) is standard game-audio practice, not taken from any of the four.
