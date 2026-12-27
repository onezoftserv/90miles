## Context

`AnimoAuras.around` reads what stands round a player from the scene: other players, lit fires, structures, creatures and the places and companions of the `animo_auras` group. Aboard there is no companion body (`CompanionKeeper.board` frees it), only the keeper's member and a drawing (`CrossingCompanionsLook`), so nothing was found. The castaway was never more than a state of his encounter (`CrossingEncounter.state`, the peer who took him).

## Goals / Non-Goals

**Goals:** nobody is told they are alone with somebody beside them; the man one pulls up is seen; the same on every peer; the same with one player, offline.

**Non-Goals:** no new number, no needs, lines or work for the castaway, no change to who may board or how many fit. He takes no place of the vessel's capacity.

## Decisions

1. **One list of who rides, on the crossing** (`Crossing.passengers()`): the companions the keeper has aboard with this crossing's riders, then whoever an encounter took aboard. The drawing and the meters read the same list, so nobody is seen and not counted, or counted and not seen. It was the drawing's own function before; a rule may not ask a drawing.
2. **Company, not each one's own aura.** Ashore Papo with an empty flask sinks Ánimo and El Chino near a fire does too. At sea the companions' meters wait (`a-bordo`), so aboard they are only company. All of them together count once, as three friends do.
3. **Measured from the middle of the deck**, with the row's own five tiles. A rider swept off by a wave and left behind is alone in the water; one beside the raft is not.
4. **The castaway is data**: `EncounterTuning.rides_as` names a look. The turtle, the pod and the other raft name none. His look is made of parts the game has (the beard of the floating picture, the rags in the pale colour of the shirt he waves).
5. **He sits after the companions**, so nobody changes seats when he climbs up.

Reference games:
- Shattered Pixel Dungeon: `Mob.holdAllies` and `Mob.restoreAllies` (`actors/mobs/Mob.java`) take allies off the level and set them down on the next beside the hero. Borrowed: whoever travels with you is still with you in between. Rejected: having them out of the world on the way, which is what went wrong here, because our way is a level of its own.
- Brogue CE: `startLevel` (`src/brogue/RogueMain.c`) lets the followers near enough go down with the player. Already how companions board.
- DCSS: `tag_followers` (`crawl-ref/source/mon-transit.cc`), the same rule on stairs. Nothing more to take.
- Don't Starve Together (wiki pages "Sanity" and "Followers"): friends and some followers give a small aura of sanity to whoever is near, wherever they are, on a boat too. Borrowed: the aura goes with the person and not with the ground.

## Risks / Trade-offs

- Ánimo falls less on a night crossing for whoever travels with a companion: about 5 a minute that it should never have lost, and 2 that a companion gives ashore. A crossing takes two or three minutes.
- The run bot takes companions seldom, so its tables hardly move; whoever measures next has one more thing to know.
