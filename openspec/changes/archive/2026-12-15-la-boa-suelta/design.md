# Design: la-boa-suelta

## Decisions

- **A floor on the boa, not a weaker boa.** The squeeze stays 10 a second for 5 s and the mash stays 50%, so the garden still costs a careless player most of their health. What changes is the end: the hold lets go instead of squeezing past 15 health. Two careless holds from full now leave 20, not 0. Other harm (thirst, a crab) can still finish a player the boa left low; that is the island, not the snake.
- **Data, default off.** `spare_health` is 0 on `GrabData` unless a creature sets it, so a later crocodile grab can still drown you.
- **Let go, don't clamp.** The squeeze that would pass the floor is skipped and the boa sinks for its retreat, as after any hold, so a low player gets the 30 s to walk off.
- **The bot plays the hint.** "If it grabs you, mash the button" is on the creature's hint and its field note, so a pinned bot presses interact every other step (the hold reads rising edges). A boa that has risen or held is a known spot: the attentive evade step keeps it at 2.2 tiles (its reach is 1.25), like the crabs and the man o' war. A hidden boa that has never struck is not known: the bot cannot see it.

## Reference games

- DCSS: constriction (`constrict.cc`): constrictors hold and crush but the struggle chance rises each try, so a hold never lasts for ever. Borrowed: a hold should end before it ends you.
- Brogue CE: `MA_SEIZES` monsters (eels, bog monsters) hold and bite; the danger is the bite, not the hold. Borrowed: the hold itself is not the killer.
- Shattered Pixel Dungeon: `Roots` pins without damage. Considered (a damage-free hold) and rejected: the garden would stop being a scare.
- Don't Starve Together (wiki page "Grumble Bee"/"Spider" style nuisance mobs): nuisance creatures that wear you down but rarely kill alone. Borrowed only as the idea of a nuisance creature; nothing else.
