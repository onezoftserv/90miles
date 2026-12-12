# la-bulla: design

## D1. One reader per peer, from synced state

`CreatureSounds` follows the pattern of `RunSounds` and `PatrolCues`: a node under the HUD that each frame reads what this peer already holds (each creature's synced `state_id`, `windup`, `hit_serial`; each `RouteSighting`'s `shown()`, `freed`, `fed`; each `RaftStove`'s `lit`; each boss's `BossBar.shown` and `share`) and asks `AudioManager` for cues. The first state seen of anything only seeds. It listens to `SceneTree.node_added` for `SwingArc` and `DeathPuff` nodes under its session, which every peer already draws from the host's RPCs, so no RPC is added and `coop_session.gd` is not touched.

## D2. Voices on the creature, everything else in one tuning file

What a creature says is on its `CreatureData` ("Sounds" group), because a new crab must never need a script edit. The state sounds are keyed by the brain's own state names (`CreatureBrain.names()`), so they read like the brain code (`RISE`, `STRIKE`, `DART`, `REST`, `DRIVEN_OFF`), and `test_creature_sounds.gd` fails on a name the brain does not have. The rest (swing, puff, boss, sightings, turtle care, stove, hearing distances) is `CreatureSoundTuning`.

## D3. Placement

A cue within 6 tiles of the local player plays at its bank level, fades to -16 dB at 22 tiles and is not played beyond. Its side is its horizontal offset over 18 tiles, up to 0.8. `play_sfx_at` already routes off-centre one-shots through the side bus (patrol-sounds).

## D4. The sounds

Made by `tools/audio/sfx.py` from recipes in `sounds.json`, byte-for-byte reproducible: hits are a thump plus a slap (flesh), a clack (shell) or a wet slap (fish); the moray is a rising string of bubbles and a hiss; the jellyfish a crushed falling zap; the picúas a flurry of small splashes; the tiger's sting three low drum hits under a dark minor chord. Levels are set in `sound_bank.tres`, not in the files.

## Reference games

- **Shattered Pixel Dungeon** (`core/.../Assets.java`, class `Assets.Sounds`; `actors/Char.java` `attack()`; `actors/mobs/Mob.java`): a small shared set of hit sounds (HIT, HIT_SLASH, HIT_STAB, HIT_CRUSH, HIT_STRONG, MISS), with the pitch varied a little on each hit. Borrowed: a handful of shared hit sounds by material (flesh, shell, fish) instead of one per creature, and a random pitch spread on each (the bank's `pitch_spread`). Rejected: a sound for a miss distinct from the swing (our swing always whooshes; a miss is told by the grey arc).
- **DCSS** (`crawl-ref/docs/options_guide.txt`, option `sound ^= <regex>:<file>`; `crawl-ref/source/sound.h`): sounds are an optional layer keyed to message text, off by default. Borrowed: sounds as a pure output layer the game never depends on. Rejected: keying on text; ours keys on synced state, because co-op peers do not share message logs.
- **Brogue CE**: has no sound; nothing borrowed.
- **Don't Starve Together** (wiki pages *Mobs*, *Tentacle*, *Hound*, *Bosses*, *Malbatross*; in our own words): every mob has its own idle, attack-warning, hit and death sounds, and a boss's arrival has a musical sting. Borrowed: a per-creature tell before the attack (our windup sound), a hit and a death sound per creature, a boss sting when its bar appears. The Tentacle's rising-out-of-the-ground sound is the model for the moray's rise. Rejected: idle chatter on a loop for every creature (too much noise on small islands with 4 players; maybe later per creature).
