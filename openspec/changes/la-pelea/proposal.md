# Proposal: la-pelea

## Why

Players cannot hit anything. Every item file already carries `weapon_damage`, reach and uses, every creature carries `health`, the Ex-militar's card says "hits harder" and `CreatureCounterData.Trigger.WEAPON_HIT` exists, but nothing reads them (the adversarial review, 2026-12-10: "no player attack"). Don't Starve Together's loop leans on a plain, readable fight: you swing what you hold, the struck one turns on you and calls its kind, and a kill drops something worth the risk. This is the third DST pass's first idea and the base the next three changes (la morena, el tigre, el álbum) stand on.

## What Changes

- **The attack button** (`attack`: Space, right trigger). A press asks the host to swing what the player has in hand at the nearest creature within reach. A press during the recovery from the last swing does nothing.
- **What you hold decides the hit** (all data): its `weapon_damage` (a bare hand 3), its reach (a bare hand 1 tile, the spear 2; a 0.6-tile slack for the creature's body) and, by weapon class, the time to the next swing (a blade 0.55 s, a spear 0.9 s, a hand 0.8 s).
- **A sneak hit** (Brogue CE's): a creature that is asleep, tangled or after nobody takes 3 times the damage, 5 times from a short blade (the knife, the broken bottle). Stealth now pays in a fight.
- **A swing costs** 1 energy. A landed hit spends one use of the weapon, and a miss spends none. A swing is heard 2 tiles off, and a landed hit 5 tiles off, so nests, dogs and the guard hear a fight.
- **The struck creature reacts** (DST's): a chaser turns on its attacker and calls its kind (the existing pack call); a gull flies off; a sleeper wakes.
- **A kill** drops the creature's loot and anything it stole where it died, is counted in the run's record (`RunRecord.kills`), and every peer sees a puff of dust.
- **Every peer sees the fight**: the swing is drawn as a short arc towards the target (grey on a miss), and a struck creature flashes white (`Creature.hit_serial`, synced).
- **Who can be struck**: creatures with health. People (the guard, the squad) and creatures with no health (dogs, nests, the boat) cannot. You run, hide or give up; you do not fight the State.
- **Data**: land and raid crabs 6 health (a fist takes two hits, a knife one), the land crab drops one raw crab, the hutía has 4 health, the reef shark drops 2 raw fish, the Ex-militar's `MELEE_DAMAGE` ×1.5.

## Solo

Every part is a one-player action with no teammate. A solo player can kill a thief crab, a hutía or, with patience and a spear, a shark. Tests with exactly 1 player, offline: `test_la_pelea.gd` and `test_la_pelea_solo.gd`. Host and client: `test_la_pelea_net.gd`.

## Numbers (provisional, all data: `pelea_tuning.tres`)

| What | Value |
| --- | --- |
| Bare hand | 3 damage, 1 tile reach, 0.8 s |
| Blade / spear / thrown | 0.55 s / 0.9 s / 0.7 s between swings |
| Reach slack | 0.6 tile |
| Sneak hit | ×3; knife and broken bottle ×5 |
| Swing | 1 energy; noise 2 tiles; a hit 5 tiles |
| Wear | 1 use a landed hit |

## Calls made without the owner (recorded, revisit after playing)

1. No aim: the swing goes to the nearest creature in reach, like DST's attack key. Facing is drawn, not simulated, so it cannot be the rule yet.
2. No knockback and no camera shake (the owner chose against both earlier).
3. People are never struck. Satire aims at the system: a fight with a soldier would make the guard an enemy to beat instead of a State to escape.
4. Raid crabs drop no meat, so a raid stays a threat, not a meal; the thief crab drops one, as payment for catching it.
5. A swing is refused underwater (diving).
6. No combat skill XP yet: `la-practica` (another thread) owns skills; it can award COMBAT from `RunRecord.kills` later.
