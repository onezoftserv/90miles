# Design: quien-mira-oye

*Quien mira, oye*: whoever watches, hears.

## Decisions (each with its reason)

- **D1 One question, asked in one place.** Seventeen listeners each looked up their own player's body. They now ask `EarSpot`: whose body, which peer, and where. The next listener asks it too, and a test names the rule.
- **D2 The view decides, the session remembers.** `SpectateView` already works out whom to watch, on every peer, from what it holds. It writes the body on the session (`watched`), where every listener has a hand on it. It is a plain variable: not synced, not saved and not read by any rule.
- **D3 Around a player is shared, about a player is not.** The bark beside the friend is heard. The friend's thirst is not: the panel with their meters shows it, and an alarm for a thirst that one cannot quench is only noise. So `AlarmSounds`, the bag, the prizes and the eye over the head still follow the own body.
- **D4 The crab's ears are the crab's, its air is the friend's.** Steps, barks and calls are placed around the crab. The beds and the tune are those of the island, which it shares with the living by definition.
- **D5 No fade between two friends.** The view cuts, and the ear cuts with it. The loops have their own fades of a second.

## Reference games

- **Don't Starve Together** (wiki "Ghost Characters": the dead stay in the world as ghosts, walk, and see and hear the living until somebody brings them back): borrowed, death in a party does not take the player out of the place where the game goes on. Rejected: a ghost's own muffled world; ours is a friend who watches.
- **Shattered Pixel Dungeon** and **Brogue CE** end the run with the only hero (`Hero.java` `die()`, `RogueMain.c` `gameOver()`), and **Dungeon Crawl Stone Soup** shows other people's games in its web tiles without sound (`webserver/`, the lobby's spectators). There is nothing to borrow for a party.

## Solo

One offline player hears with their own ears, alive and dead: `watched` is never set in a solo run. A test holds it.

## Risks

- **A listener that is written later and looks up the own body.** The rule is in the spec and in `EarSpot`'s own words, and the review of a new listener starts there.

## What the second reading changed (2026-12-22)

- Six older sounds still asked the own body: the patrol's motor, the end of a crossing, a coconut, a bolt, a nest and an animal that gives up. A fire, the drone, the plane and the radio measured from the friend while a crab walked elsewhere.
- On boards each has a hull of their own: turning from one friend to another is no hit and no mending.
- `EarSpot` names no class that a creature does not know already. With `Cangrejos` in it, the creatures' scene led back to the island's while that was being read, and the raft's building site was missing. A test holds the site.
