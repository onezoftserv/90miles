# Proposal: yunior

## Why

The fifth ending, *El Niño* (`los-finales`, #223), plays when a companion whose NPC names it as its `arrival_ending` reaches land, and its scene already speaks as Yunior. But Yunior does not exist, so the secret ending can never play. `docs/CHARACTERS.md`: twelve, from Santa Cruz del Norte, alone on a cay for eleven days after the raft split, eating sea grapes and crabs he cannot cook, waiting for an uncle who is not coming. He wants not to be left, and attaches to whoever feeds him first. He eats half rations, cannot swim far, panics near sharks (morale −10 to everyone), is small enough to ride anything ("he fits anywhere"), and if he reaches land, *El Niño* plays. The companions' hunger (`la-jama`) is the system his joining needs.

## What Changes

- **Yunior is content** (`resources/npcs/yunior.tres`, `dialogue/yunior_talk.tres`, `dialogue/yunior_libreta.tres`, `scenes/npc/looks/yunior.tres`), with `arrival_ending` 4 (*El Niño*).
- **His own roll.** New `NpcSpawnRuleData.own_roll`: a companion whose rule has it is not in the lot and does not count toward its three; it rolls its own chance from the run seed (sha256, the lot's draws) and stands on one island of its range, or none. Yunior: islands 2 to 5, chance 0.4, on scrub or dune (hiding).
- **He joins when fed.** A talk with nothing to eat in hand plays his greeting and his ask for food, and he stays. A player holding food at his standing figure gets "Darle de comer a Yunior"; the hold hands one over on the host (the companions' food rules: nothing raw, rotten or unknown) and he joins, already eating, with his first feeder's name on him.
- **He follows his feeder.** `CompanionData.follow_mode` FIRST_FEEDER (in the data since the start, read now): he walks after the player who fed him first while that player is alive and ashore, else after the nearest; if his feeder is dead or gone, the next player to feed him becomes it.
- **Half rations, starts hungry.** `consumption_mult` 0.5, `start_hunger` 15: he is "Tiene hambre" from the start until fed. 60 health, a small flask (40), the company aura.
- **He fits anywhere, swims little.** `seats` 0 (any vessel, the turtle with one adult); `max_swim_tiles` 12.
- **Sharks scare him.** New `CompanionData.panic_creature_ids`, `panic_tiles`, `panic_morale`: when a reef shark or El Tigre comes within 6 tiles of him ashore, every living player loses 10 morale and he shouts, once per creature per landing.
- **The endings.** Arrived: *El Niño* (its scene is the endings thread's). Lost: his phone on the empty chair (*Los que llegamos*) and the goal he drew in the sand, in *Solo*'s last traces (`last_wall`). Left behind: −20 morale to everyone.

## Solo

One offline player finds him hiding on the cay his roll picked, hears him ask for food, holds out a cooked fish and he joins, eating; he follows that player; a reef shark near him costs 10 morale once; he boards any vessel without a seat; landed, *El Niño* plays. A raw fish is turned down. `test_yunior_solo.gd` plays it through the real shell; `test_yunior.gd` holds the rules (the roll, the data, the follow, the fear, the ending pick); `test_yunior_net.gd` checks a client's feeding through the host, his body and his follow on the client, and the fear heard there.

## Out of scope

- His quests *El teléfono* (a solar charger from the wreck, the call on the last island) and *Tío* (his uncle's body on a later island, told or lied about): the next change.
- A child's body and a head of his own: he is drawn on the people parts' man's body with a short tracked hair part and a clothing ramp of his own, until a smaller body is drawn and his head is drawn with the other companions' heads.
- His fear at sea: companions wait aboard (a-bordo), so his fear is ashore, where reef sharks hunt the shallows.
- AI lines (handwritten in v1).
