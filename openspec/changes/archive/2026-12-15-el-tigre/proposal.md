# Proposal: el-tigre

## Why

The game has no bosses and no act-closing set pieces (the adversarial review: "0 bosses"; every reef island plays the same). `GAME_DESIGN.md` names one boss per chain, and the reef's is the tiger shark, *el tigre*. Don't Starve Together's bosses are what players remember: a named giant with a bar, a rhythm to learn, an opening to punish, and a reason to deal with it rather than walk past. This change makes island 5, the last of act 2 ("El arrecife"), the tiger's island.

## What Changes

- **El tigre** (`creatures/el_tigre.tres`, `boss_kind = CREATURE`): a big shark with 300 health. A strike does 60 with bleeding, and it needs no blood: any swimmer in deep water will do. It hunts 14 tiles round, keeps 2 tiles off the shore, and its tell is 1.6 s. It drops 6 raw fish if killed. It is the reef chain's `boss_id` and comes only to the run's island 5 (`CreatureSpawnRuleData.island_indices`, new, empty means any).
- **Its brain, `TigerHunt`** (extends the reef shark's `PatrolCircleStrike`):
  - **A hit in its tell drives it off**: the fin is up and the gills show. It swims out to sea and hunts nobody for 120 s. Any other hit only hurts it and turns it on a swimming striker.
  - **Enraged under half its health**: its circles are half as long.
  - **It rams a launching raft**: while it hunts (not driven off, not dead), a raft that leaves its island starts the crossing with 25 less integrity. That is one ram, once (`IslandRoutes.launch_rammed`).
- **A boss bar** (`BossBar`, DST's boss health bar) on every peer near it shows its name, its health (synced for bosses only) and one line of what it does now: "Ronda el cayo: embiste la balsa que sale", "Se fue mar afuera... por ahora", or "¡Está brava!". The boss is drawn 1.6 times its kind's size.

So island 5 asks one question before you leave: launch now and eat the ram, wait it out at night, or go into the water with a spear and hit it in its opening.

## Solo

Everything is one player's: a lone player can drive it off from the shallows' edge with a spear (2 tiles of reach) or launch and take the ram. Tests with exactly 1 player, offline: `test_el_tigre.gd` (rules) and `test_el_tigre_solo.gd` (island 5 has it, island 3 does not; the ram; the bar).

## Calls made without the owner

1. BESTIARY's first draft had "you do not kill it" and "three dives into the wreck". Wrecks under water do not exist yet, so the trick is the launch instead. It can be killed, slowly, because a boss you can never beat is a wall, not a fight.
2. No "Combat ≥ 2" gate on the gill hit. Any player and any weapon (a bare hand too) can drive it off in its tell.
3. The burning tarp and the dawn dolphins (BESTIARY's other counters) wait for their own changes.
4. 25 integrity a ram, not "breaks a raft in two hits": a rammed raft still has a crossing to survive, and the launch refusal under 30 still stands.
5. Art: the reef shark's frames, drawn larger. A one-eyed tiger with the float on its tail is an art task.
