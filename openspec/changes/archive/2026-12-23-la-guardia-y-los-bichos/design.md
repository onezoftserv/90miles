# Design: la-guardia-y-los-bichos

*La guardia y los bichos*: the guard and the critters, the two things that chase you ashore.

## Decisions (each with its reason)

- **D1 The animals stay data.** A creature's sounds are fields of its `.tres` (`la-bulla`). Two things were missing and are now fields too: a loop that lasts as long as a state (`state_loop_ids`), and a sound for one turn only (`"WANDER>FOLLOW"`), so a stray wags its tail when it takes to you and not each time it stops barking.
- **D2 The shark's strike is read from its retreat.** `PatrolCircleStrike` enters STRIKE and RETREAT in one tick, so no peer ever sees STRIKE. RETREAT has no other way in. Changing the brain to hold STRIKE a frame would touch the simulation for a sound.
- **D3 The eye is a loop that grows.** It fills over seconds and can empty again. A cue at the start says too little and one at the end too late. It starts at a third of its level, so that the first glance is noticed.
- **D4 Cover is told only with a guard about.** Players crouch in bushes all day to pick things. A "shh" each time would be a joke told four hundred times.
- **D5 The relief waits a second and a half.** Soldiers lose and find a player again while they run past. It is heard only when no guard runs after anybody any more and nobody was caught. In co-op a friend's narrow escape is everybody's.
- **D6 A soldier's shout stays his.** He already shouts his line with his instrument (`la-habladera`). The whistle comes under it, no oftener than every 4 s for a whole squad.
- **D7 The informer's saucepan.** What gives a player away should be something they would laugh at when telling it later. The noise was already in the rules (12 tiles, which the patrol answers), and now the players hear it too.
- **D8 The nearest crab stands for the wave.** Fifteen crabs with a loop each would be a drum machine. One loop, from the nearest, and it grows as they come.
- **D9 The gull that robs you laughs, and its laugh replaces the theft's own sound.** Two for one coconut is too many.

## Reference games

- **Shattered Pixel Dungeon** (`AlarmTrap.java`, `GuardianTrap.java`: `Assets.Sounds.ALERT`; `Mimic.java`: `Assets.Sounds.MIMIC`, a little higher or lower for each kind of mimic; `Mob.java` shows an alert over the head as it notices): borrowed, one plain sound for "they know", and a creature giving itself away by its own sound. Rejected: one alert for every creature, since here it matters who.
- **Brogue CE** (`Monsters.c` `wakeUp()`: one that notices wakes its whole horde): borrowed as an idea for the squad, that one whistle speaks for all of them.
- **Dungeon Crawl Stone Soup** (`mon-enum.h` `shout_type`: a shout, a bark, a howl, a hiss, a croak, a squeak, a laugh, each creature with its own; `shout.cc`: a shout is a noise others hear): borrowed, that each kind of animal has its voice as data. Rejected: that voices are noise in the rules. Those that are here (a bark, a colony) already were.
- **Don't Starve Together** (wiki "Hound/DST": the pack is heard before it is seen; wiki "Birds": small birds that land, peck and leave): borrowed, the howl as the pack sets out, and a small sound for a bird that takes off. Our birds had the flight and not the chirp.

## Solo

A lone player hears the whole hunt, their own handcuffs and their own way out of them, offline and with no second peer. A teammate's capture is simply never there.

## Risks

- **The colony is a loop next to a place where players stop.** It is a bed (the quietest tier), by day only, and gone 16 tiles away.
- **The eye's string could wear.** It only plays while something looks at the player, which is when they want to leave.

## What the second reading changed (2026-12-22)

- An arrest of the last sitting is not heard again as the run opens: a player's first two seconds only seed (`settle_s`).
- The crocodile's jaws close as it bites, on somebody or on nobody. When it lets go there is a splash and no second bite.
- The patrol boat's alert is written "Dan la alarma": it may have heard a noise or seen smoke, and not you.
