## Why

Forty whole runs were played by the test bot and read from beginning to end as a player meets them. The companions are who a player spends the run with, and they are where the reading jarred most. A companion shouts that it is hungry and, asked, says the same sentence. It says it again after a bite, again a minute later, and nothing else while its friend lies dead. When one of them dies, only a badge changes. With the launch in plain sight Tania says it will be along "just now". In the middle of the hurricane Papo introduces himself, and the others bring up last week's favour. Whoever was in the coast guard's boat with the player talks of the arrest as if a cousin had told them. Four of them open with "You did a favour". And somebody who landed in Florida with the player greets them in the next run as a face they half remember.

They also have four things to say on a trip of an hour.

## What Changes

- What a companion shouts counts as said: the talk after it goes on with another line, for every state whose lines take turns.
- The hungry call comes back only after a real meal. A bite is answered as a bite, one line each.
- A loss nobody has spoken of goes before the companion's own need, in the same talk. A need told to a player is not told to them again for a minute and a half: the badge says it, and the talk goes on to news and small talk.
- A companion's death is told to every player on the notice row, when they can read it. While everybody ashore sleeps, the others do not mourn nor chat to nobody.
- Tania knows when the boat is already there. Papo greets as one does in a hurricane, and all nine have a word for it.
- What the companions have to say goes in order: who is missing, what is happening now, what already happened.
- Who was taken by the guard with the party says so as somebody who was there.
- The favour is named by everybody, told in two ways by four of them, and only Tania and Yunior still open with "You did a favour".
- Whoever landed with the player says so once, in the next run. Whoever was met in a run that was given up was met all the same.
- Eight more things to say on the trip and three more ways to be hungry for each of the nine, and two introductions that shared a joke no longer do.

Ramón's own lines for all this are in `gente-con-memoria`.

## Capabilities

### New Capabilities

### Modified Capabilities
- `npcs-dialogue`: "A shout and the talk after it", "A need told once", "Now before then", "Caught together" and "More to say on the trip" added; "A hungry companion says so", "Feeding a companion", "Tania reads the patrol's log", "Ni muerto" and "Word gets round" changed.
- `endings-progression`: "NPC memory" counts runs given up and the runs that landed together.
- `content-data`: "The landed-together condition" added.
- `ui-shell`: "A companion's death is told" added.

## Impact

`companion_keeper.gd`, `npc_talk.gd`, `npc_keeper.gd`, `news_keeper.gd`, `conocidos.gd`, `recuerdos_keeper.gd`, `perfil.gd`, `run_snapshot.gd`, `run_save_keeper.gd`, `condition_data.gd`, `condition_check.gd`, `coop_session.gd` (one signal, two more rows in the message a client brings its profile with), `player.gd`, `run_hud.gd`, `game_shell.gd`, a new `mate_watch.gd`, one tuning value, and nine talk files. 198 lines, new or reworded, in Spanish and English (`lines.md`). A saved run from before opens as it was. No price, meter, route or creature changes.
