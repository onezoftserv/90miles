# Proposal: perro-flaco

## Why

The DST study (engagement review row "El perro flaco"; bosses row of the same name) asks for a companion that is a trade and not a gift: it tells you something you could not know, it costs you something every day, and it can get you caught. Wave 1 gave the islands wildlife that scatters when a threat is near (creature-tells "La desbandada"); the dog is the same warning made earlier, louder and at a price.

## What Changes

- **The stray** (new `creatures/stray_dog.tres`, "Perro flaco"; new behavior STRAY_FOLLOW, `StrayFollow`): on some islands from the second (rolled by `CreaturePosts`, noisy-nests), a thin dog keeps to the spot it is found at.
- **Fed, it follows.** With any food in hand the dog's prompt is "Darle comida a"; one unit is eaten and the dog follows whoever fed it for 180 s, on dry land only. Anyone may feed it; the last hand is the one it follows.
- **It barks before the threat arrives.** While it follows, a creature the wildlife would scatter from (any with a `scare_radius_tiles`: raid crabs, the squad's soldiers, the patrol boat, the shark) that comes within that radius **plus 4 tiles** of the dog makes it bark: it stops, faces the threat, and every peer sees rings and "¡JAU!" on that side. So the bark comes a second or more before the gulls go, and says which way. It barks again every 8 s while a threat stays that near. A sleeping threat (sueno-acumulado) is not barked at; a shark only while the owner is in the water.
- **The bark is noise.** Each bark is a noise of 12 tiles on the world's bus. A patrol boat within 12 tiles answers it as it answers any noise. The boat is first barked at from 16 tiles, where it cannot hear; if it comes on, the next bark gives the owner away.
- **It must be fed.** When the 180 s are up it is hungry (three grey dots) for 45 s and still follows and barks. Fed in that time it stays. Otherwise it leaves: it walks back to its spot and is a stray again, and can be fed again.
- **It stays on its island.** It does not swim and does not board the raft. Taking it along would need a seat, a rider state and a place in every crossing beat; that is not cheap, so it is not done, and the codex says so.

## Solo

Nothing here needs a teammate: one offline player feeds it, is followed and warned. Co-op adds only that the last hand to feed it owns it. Tests run with exactly 1 offline player (`test_perro_flaco.gd`).

## Numbers (provisional, all in `stray_dog.tres`)

| What | Value | Field |
| --- | --- | --- |
| A meal | 180 s | its `ITEM_FED` counter's `duration_s` |
| Hungry before it leaves | 45 s | `retreat_time_s` |
| Hears a threat beyond the wildlife's radius by | 4 tiles | `hearing_radius_tiles` |
| Bark noise | 12 tiles | `emitted_noise_radius_tiles` |
| Between barks, and a bark's length | 8 s, 0.8 s | `attack_cooldown_s`, `windup_s` |
| Speed, and how near it keeps | 4.5 tiles/s, 1.5 tiles | `speed_tiles_s`, `attack_range_tiles` |
| On an island | 0.4 from the second | `creature_posts.tres` |

A raid crab walks 3 tiles/s, so 4 tiles is a little over a second before the wildlife and about 3.5 s before the crab.

## Calls made without the owner (review after playing)

1. "It leaves" means it leaves its owner and goes back to its spot, not that it is removed: a player who ran out of food can win it back.
2. The dog reuses creature fields with other names (`retreat_time_s`, `attack_cooldown_s`, `windup_s`, `attack_range_tiles`) instead of adding six new ones; the table above and the brain's header say which is which.
3. The bark has no cue in the sound bank: it is drawn (rings and the word) and silent.
4. An unfed stray does not bark at anything. The dog that barks at the player is the fisherman's (noisy-nests).
5. It stays on its island.
