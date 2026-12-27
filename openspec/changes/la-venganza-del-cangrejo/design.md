# Design: La venganza del cangrejo

## Context

Read against main at `7106203d` on 2026-12-23; the facts with files and lines are in `/mnt/project-files/v2-specs/medidas/facts/claws.md`, and the try of the rule in `v2-specs/medidas/tries/cangrejo.md`.

- **Who runs a raid:** `RaidDirector` (`scripts/ai/raid_director.gd`), host only, with the numbers of `resources/threat_tuning.tres`: one nest an island from the second on, one raid a night at most.
- **Size does not change the answer.** A raid crab enters no water. In the shallows, waves of 2 and of 4 both took nothing.
- **What it costs is time.** With raids on island 1 the careful bot stays there 89 s longer, and in six of ten runs its thirst there falls from about 33 to about 14. Not one of its deaths was a crab.
- **Most raids never happen today**, because a party that lands by night has 150 s of grace: a raid can come on 41 of 192 stays on islands 2 to 6. At 45 s it is 76.
- **A nest fits on every island** a run can reach but the secret cay, 12 to 18 steps from the landing.
- **The kick** (3 s, 15 energy) pays a raw crab and sets the growth to nothing. It has never called off that night's raid.
- **The nest already takes food:** its sleeping bait goes through `Feeding`, by hand, with a press.

## Goals / Non-Goals

**Goals:** a raid on most nights, met on the first; a second answer to it that is not standing in the water; the crab as somebody one can deal with.

**Non-Goals:** a stronger crab, a queen, a boss; crabs that drop food (four to nine raw crabs a night would be the easiest meal in the game); more land crabs, which are another animal; anything that lasts from one island to the next.

## Decisions

- **D1. The complaint has an office.** Raids alone are a tax in thirst. With la cuota each night asks a question one can plan for: pay it in food, which here is mostly water too, for a coconut is both; be gone as it gets dark, before the wait is over, with less gathered (by day the patrol of islands 1 and 2 sees who leaves); or stay, keep the food and drink the difference afterwards.
- **D2. Two a head, one more a night.** Two coconuts are what a careful player has left over on an ordinary day, not on a bad one. One more for each night grown, so staying four nights on an island is not bought with the change.
- **D3. Any food, the bad one too.** He takes what one gives him: that is the joke of a ration, and it finally gives something that went bad a use. The row has a word for a crab, for a coconut and for what had turned. **The smallest goes by threes.** A sea grape is 5 of hunger, ten to a slot, and two or more of them lie on 27 of 43 first islands: at one for one the answer would be the same every day and cost nothing. **And no plant without a name:** two or three lie on every island, count as food in the data and are eaten by nobody, so they were the exact price, free.
- **D4. A late fee and not a closed door.** Whoever forgot, or landed as it got dark, can still walk up to a dozen crabs standing in line and pay. It is one piece more and the best half minute of the medida: they are looking at you.
- **D5. Kick or pay.** A kick that called off the raid would be a chore that always pays, and would make the medida easier than a normal run. Kicked in, the nest takes nothing that day; with one piece in it, it cannot be kicked. One of the two a day. From the first piece and not from the last, for with seven of eight left one friend with empty hands could throw away everybody's coconuts. Whoever kicks an empty one is named to the rest: then it is the joke of the evening.
- **D6. Forty-five seconds of grace.** The 150 were put there because a night landing went from the raft straight into a wave with no energy left, and a patrol found it in the shallows. With 45 there is time to walk away from the beach or to pay, and none to settle in. The rolled wait still counts if it is longer.
- **D7. Four on the first two islands.** Two, as today on the second, is not a complaint. Three were tried as well ("Numbers").
- **D8. It is told at dusk, and on landing by night.** The night comes 60 s after dusk. The first time with how much and which way, because the first nest of a new trip has not been seen by everyone; after that, in one short line. The careful bot landed by night on islands 2 to 4 in 91 of 122 stays, so most players would never have had a dusk to be told at: they are told as they step ashore, each time, with 45 s before them. Whoever paid hears nothing. The warning's own line of the game cannot be trusted with it, for it is an alert written again each second, over which a plain row waits and is thrown away: so the ration's rows go at its priority.
- **D9. In code.** `Nest` gets a state `PAID` at the end of its names, and two numbers synced on the nest alone (the pattern of `theft_serial` for the galleguito): `shown_fed` and `shown_owed`, which is 2 for each living player, plus the nights grown up to `growth_max_nights`, plus 1 while the wave stands, and 0 when there is nothing to pay (paid, the wave gone). Kicked in it keeps what it is owed, so the prompt stands and the press is refused with its words, and its `shown_fed` is -1 until the night is over (the prompt reads it as 0): with a wave at it a kicked nest is `STIRRING` like any other, and a guest's screen would lay plates that nobody may fill. One number could not write "1 de 3" on a guest's screen, for the nights live on the host. **Its handle stays on in every state** with the rule on: today every peer switches it off in any state but `QUIET`, so with the wave in line, paid or kicked in there would be no prompt and no press, and neither the late fee nor the refusals could be reached. With food in hand it offers the payment while `shown_owed` is over 0. Both numbers go in `_shown_state()` (`creature.gd`), or the pace of sending would not see them change. `owed()` counts the living players on the island, by `RaidDirector._players()` and not `CreatureWorld.players()` (with two sessions in one process it counts both), and is asked in `Nest.tick`: one place covers a landing, a death, a leaving and the warning. The nest goes with the run (`RunSaveKeeper._shared_cost`, `RunSave._shared_worst`, the party's keeper): today the game keeps nothing of it, so a nest kicked in at noon would take food again and a second wave would come the same night. `RaidDirector` waits on a paid nest as it waits on a sleeping one, and clears a wave in line when its nest is paid. The counter is in `crab_nest.tres` for every run and `Feeding` passes over it unless `Medidas.on(&"cuota")`, so a run without the medida has the prompts it had. The raid's dice are drawn all the same.
- **D10. Dead friends too.** A dead friend may walk the island as a crab and carry one light thing ("Back as a crab" of `coop-networking`), and nothing in the world reacts to it. Here the nest does, and it is named as the exception: a crab who takes the ration over is the joke nobody would forgive us for leaving out.
- **D11. The bot** pays by day when it has two pieces over what it needs until the next island, and with the wave in line if it is beside it; with the raft half built it goes on with it from the water. `--medidas=cangrejo`.

- **D12. The nest says it itself.** How much is owed is on the ground: a plate for each piece, empty or served, from the moment it owes. They lie at both sides of the tile where one stands to pay, for whoever pays hides the middle; the nest is drawn 8 px higher in every state while the rule is on (its picture only: its cell, its order and all that is counted from it stay), or it is a hat on whoever pays; and its words hang 24 px over its place and not 12, or they cover the clerk. The wave of today stands on shuffled cells round the nest, which is a siege; a complaint waits its turn. So with the rule on it stands in a line from (2, 1) of the nest's cell, five to a row and back again as at a bank, each facing the one ahead, and the tile where one pays stays free. The dice of the shuffle are thrown all the same. The notebook's scrap of paper, which goes over every creature one watches, goes over one of the line and not over each.

### Numbers

For the Duet chat (the merge does not wait): the waves (4; 5 and the stage), the 45 s, two pieces and one a night, one of late fee.

Tried in a copy of the game with the run bot, alone, numbers 1 to 20 (`tries/cangrejo.md` has the rest). Raids, bites and seconds in the water are a run's.

| | Landed | Raids | Bites | In the water | Rations paid |
| --- | --- | --- | --- | --- | --- |
| Without the medida, careful | 16 of 20 | 1.25 | | | |
| The waves and no ration | 17 of 20 | 3.15 | 3.7 | 223 s | |
| The ration, paid with what is left over | 15 of 20 | 2.35 | 2.7 | 156 s | 0.65 |
| The ration, saved up for | 12 of 20 | 2.15 | 1.1 | 124 s | 1.70 |
| Without the medida, middling | 7 of 20 | 1.95 | | | |
| The ration, saved up for, middling | 9 of 20 | 2.65 | 1.4 | 167 s | 2.00 |

The landings say little: twenty numbers swing by three or four on their own. The first island says more, for there the same numbers compare. Without the medida nobody's thirst there goes under 20; with the waves and no ration it does in 12 runs of 20, with the ration in 9. The raid costs about a hundred seconds of standing in the sea, and the ration buys most of them back for two coconuts, about 15 of thirst: a fair trade and not a gift, so it is left as it is. One death in 80 runs was a crab's. Whoever saves up for it when food is short lands no more often than whoever does not pay, so nobody is told that paying is the right answer. On these numbers it goes on Saturdays.

## References

- **DCSS** (`gozag_bribe_branch` in `god-abil.cc`): one pays the inhabitants of a place, once, and for a while they let one be. The closest to this one. Borrowed: that it is the place that is paid and not each creature, and that it runs out. Rejected: money.
- **Shattered Pixel Dungeon** (`Thief.steal`, `actors/mobs/Thief.java`): the one who takes a thing and runs, whom one can chase. Our raid crab already does it. Rejected: chasing it as the answer, for nine of them.
- **Brogue CE** (the monkey of `Globals.c`, `MA_HIT_STEAL_FLEE` in `Combat.c`): the same, with one's thing on it until it dies. Rejected for the same reason.
- **Don't Starve Together** (wiki [Antlion](https://dontstarve.wiki.gg/wiki/Antlion), [Krampus](https://dontstarve.wiki.gg/wiki/Krampus/DST), [Guides/Hound Wave Survival Guide](https://dontstarve.wiki.gg/wiki/Guides/Hound_Wave_Survival_Guide)): a creature that is given tribute so that it keeps still; another that comes because of what one did to the harmless ones; waves with a warning. Borrowed: the tribute, brought by hand to where it lives. Rejected: a count of one's sins that nobody can see. Here it is in the prompt.

## Risks / Trade-offs

- **It may be the gentlest of the ten.** It is marked so («Aprieta poco»), it is listed among the first, and it is the one whose words sell it.
- **Paying in coconuts costs thirst**, which is what ends runs. The nest's own line says it («El coco no: ese te lo tomas tú»), and a raw fish pays the same.
- **Four players owe eight pieces.** Everybody can carry some, and a party that does not want to can go and stand in the sea together.
