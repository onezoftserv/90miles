# Design: seguir-juntos

## What was decided before
The owner wants a dead player to watch until the run ends (2026-11-08, `dead-spectate`); nothing here brings anybody back. `la-pausa-larga` set the rules of leaving. `docs/REFERENCE_DST.md` ("Rollback and autosave") left a save against a host crash for later.

## Reference games
| Game | How it stops and goes on | Taken | Left |
| --- | --- | --- | --- |
| Shattered Pixel Dungeon (`Dungeon.saveAll`, `Dungeon.deleteGame`) | one player's run, deleted at the death | the file goes when the run is over | nothing for several players |
| Brogue CE (`Recordings.c`: `saveGame`) | a recording, one player | the place is built again from its seed | the replay |
| DCSS (`files.cc`: `save_game`) | one save for each character name | a name shown before going on | several runs side by side |
| Don't Starve Together (wiki: Console/Don't Starve Together Commands; `docs/REFERENCE_DST.md` "Rollback and autosave") | the server keeps the world and each player's character; whoever joins again gets theirs | the host keeps everybody's part, given back as each one joins | rolling back, a server that lives on without its host |

## Decisions
**D1. The host holds the save.** The host simulates everything, so its state is the only true one. Copies on every machine would have to be compared, and would let anybody go on without the rest. The file is `viaje-grupo.cfg`, apart from the solo run's, so one of each can wait.

**D2. The host goes on alone, the others join.** The host's run is put back before anybody else is in it. Then each friend comes in the way somebody joins a run that is going, which already brings the island, the clock, the flags and the people. Only one thing is new: the host gives a known player their part as their body appears. So a friend who comes an hour later takes the same path as one who waited in the lobby.

**D3. Who somebody is.** The player id and the hash of the secret that `coop-reconnect` gave each install. The right id with another secret joins as a new player and the part waits. In the file what is kept by body or by connection is kept under a number made from the id.

**D4. Who comes back.**
| Who | What happens |
| --- | --- |
| Nobody | the host goes on alone |
| Some | the others' parts wait in the file, island after island, with their things; they are not dead and are not counted |
| Somebody late | they appear on the shore of the island the party is on, with their part |
| Somebody dead in the run | they come in dead, and watch |
| Somebody new | they join as in any run |
| The host died in it | the lobby waits for somebody alive before it starts |

**D5. What was lost is the party's.** Counting each bag alone would take a rope from the one who handed it over and from the one who got it. So everything the party has is counted together and shared out: first to those who still carry what they brought, then to those who gave it or laid it down.

**D6. Leaving.** Only the host has "Guardar y salir", refused while anybody is at sea, caught or down. The host's game waits, 3 s at most, until each friend's has answered, because a message sent just before closing could be lost. A crash, or the window closed, costs the same as leaving, but the friends read that the connection was lost.

**D7. Dropping out is as it was.** A friend who drops has 90 s, then is out of the run (coop-networking "Disconnect handling"). In a run gone on with, a dead player who drops and joins again is still dead.

## Checked
Two real windows played by key: a run to island 2, "Guardar y salir", both programs closed and opened, gone on with by both; then the host's program killed and the same again. Both sides showed the same bags, health and cells.

## Known limits
- A friend's own libreta and creature notes of the run start again when their game was closed, as they already did after a crash.
- A player who joined from the host's own install, or with a wrong secret, has no part kept.
- A friend must join from the same install.
- A friend who has to leave early is still out after 90 s. Letting their part wait instead would also let anybody drop out of danger.
