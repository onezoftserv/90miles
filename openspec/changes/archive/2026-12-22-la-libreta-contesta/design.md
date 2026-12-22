## Context

`Objective` says one step at a time, the raft stage under way only. `IslandRoutes.hint_of` holds a worded hint for every route of every chain; `RouteWords` shows it in the notice row when the route is found, for this peer, once.

## Reference games

- **Shattered Pixel Dungeon** (`Notes.java`, `WndJournal`): the journal keeps the landmarks and keys met on each floor. Borrowed: what was once said on screen stays written where the player looks for it.
- **Brogue CE** (`displayMessageArchive` in `IO.c`) and **DCSS** (`replay_messages` in `message.cc`): the log of every message. Rejected: a log makes the player hunt; only the lines about leaving are kept.
- **Don't Starve Together** (wiki: *Crafting*, *Scrapbook*): the crafting menu shows have/need for each ingredient anywhere, and the scrapbook groups the unknown. Borrowed: have/need with the bag counted, and unmet kinds folded into a count.

## Decisions

- **D1, the whole raft, not the stage.** The row and the prompt stay on the stage under way (primera-hora); the libreta is where the total is asked for.
- **D2, only what was found.** Undiscovered ways off are not named, only that there is one: finding it is the game.
- **D3, `told` lives with the island's routes**, so it goes with the island, and every peer already hears `route_found`. A joiner gets the list by one host message, checked like the others (host only, known routes only).
- **D4, read twice a second while open**, never when closed.
- **Solo.** One player offline sees the same page; every test plays it alone.
