# Design: la-pausa-larga

## What was decided before
Nothing by the owner. `docs/REFERENCE_DST.md` ("Rollback and autosave") rejected any rollback for the player and left a save at each arrival for later; the 2026-11-05 review asked for that or a written "no". This change is that save.

## Reference games
| Game | How it stops and goes on | Taken | Left |
| --- | --- | --- | --- |
| Shattered Pixel Dungeon (`Dungeon.saveAll`, `Dungeon.deleteGame`, `GameScene`) | the whole run and each floor saved as it is, all the time; deleted when the hero dies | saved by itself all the time; deleted at the death, before the summary | saving the floor as it is (see D1) |
| Brogue CE (`Recordings.c`: `saveGame`, `saveGameNoPrompt`) | a recording of every key, replayed on load; the file goes when it is loaded | the place is built again from its seed, not stored | replaying: this game runs in real time |
| DCSS (`files.cc`: `save_game`, `save_game_state`) | "save and exit" as the normal way out, a crash save, no way back to an older save | one word for leaving, apart from abandoning; a crash costs the same as leaving | several characters side by side |
| Don't Starve Together (wiki: Console/Don't Starve Together Commands) | saves once a day; an admin can roll back | nothing | the rollback |

## Decisions
**D1. The island is begun again, not stored.** Some thirty keepers, the creatures, the raft half built and every set piece hold an island's state, and each new island type adds more. Storing them would touch all of it, and every later change would have to remember it. A run between two islands is small: the player, the people, the flags, the journey. The island is built again from the run's seed, the way a landing builds it (`IslandTravel.landing_due` holds all that a landing needs, `land_again` does it).

**D2. The worst of the two.** If going on simply returned the arrival, closing the game would undo any mistake. So the file holds two things: the run as it arrived, and what the stay has cost since (`RunSaveKeeper._cost`). `RunSave.worst` joins them:

| Thing | After going on |
| --- | --- |
| Health, thirst, hunger, energy, Ánimo, the spare revive | the lower of the two |
| Wounds, poison, a last stand and its seconds | as they were when the game closed |
| Bag and the raft's cajón | what was brought, less what is no longer in the bag, stored, put down or given to a build |
| The raft brought | its lower state; gone if it had sailed |
| Companions brought | dead if they died, else the lower of each meter |
| Day, hour, weather, the stay the norte counts | as they were when the game closed |
| Harm done to people (robbed, informed, fined) | stays (`RunSaveTuning.kept_flags`) |
| Finds, recipes, favours, new companions, the raft built | not kept: the island has them again |
| A capture under way | goes on |

So the only thing leaving gives is the island's own supplies again, at the price of the hours already spent. A player who stops right after landing loses nothing.

**D3. Closing the window is no better than leaving.** The file is written every 3 s, at once on 5 health lost, a last stand, a capture or a landing, and when the window closes. Killing the program can take back 3 s at most.

**D4. No leaving at sea, caught or fallen.** The menu says why. Closing the game at sea puts the player back on the island they left, without the raft and what was on it.

**D5. A death is final.** The file and its copies are deleted when the run is over, before the summary shows. There is one run, not several, so there is nothing to choose between.

**D6. One copy of the game per run.** Each save says who wrote it and when. A run written less than 9 s ago by another copy is being played: it is not offered, and a new run in this window is not kept.

**D7. Nothing forgotten.** `RunSnapshot` lists what is kept of each keeper and what is left; `test_la_pausa_larga` fails on a variable in neither, and on a keeper with no row. Whoever adds one decides then.

**D8. Only the game itself keeps runs.** A shell held by a test, the run bot or a recording does not, so none leaves a run on somebody's title.

## Checked
Three whole runs played by the bot, the program killed (SIGKILL) nine times in each, went on to their end with no error and left no file. A save takes 3.5 ms and 8 KB (`tests/manual/la_pausa.tscn`).

## Known limits
- Co-op: not kept. The host's file would need each player's part and a way to give it back.
- An update of the game between the two may draw the same island differently; the player still lands on its shore.
- An effect still waiting out its delay (a few seconds after eating) is not kept.
