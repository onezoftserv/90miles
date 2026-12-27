## Context

`SpeechBubble.tucked` says that a friend's words have no room. `PartyMarks` wrote a phrase at the view's edge when its speaker was out of view, and since `una-vuelta-mas` also when its bubble was tucked. It was made for the island (`mira-pa-lla`), and dropped everything once either player had left it, which on a raft is everybody.

## Reference games

- **Shattered Pixel Dungeon**: `actors/mobs/Mob.java` (`yell`) writes what is shouted in the log, a place of its own that nothing on the map covers. Borrowed as an idea: what a friend chose to call out has a second place. Rejected: the log itself, which we do not have.
- **Brogue CE**: `Time.c` passes `REQUIRE_ACKNOWLEDGMENT` to `message` for what the player must not miss (starving, paralysed), and the game stops until it is read. Rejected: a game in real time with four players cannot stop for one. What stays is that a danger does not make room for small talk.
- **DCSS**: `message.h` (`msg_channel_type`) and `message.cc` give messages channels, with `MSGCH_DANGER` and `MSGCH_WARN` apart from talk (`MSGCH_TALK`). Borrowed: lines of different weight are not equal on screen; `called` is our one mark of that kind, for the phrases of the wheel.
- **Don't Starve Together** (our notes, `docs/REFERENCE_DST.md`): what a player writes stands over their character and in the chat's history. Nothing more borrowed.

## Decisions

1. **The nearest free place, not the edge.** A speaker in view has a place on the picture. The plate stands as near them as the windows and the other words let it, with its arrow toward them, so that "¡Cuidao!" is read where the shark is. It covers no player, no crab of a dead one and no name while there is a place that does not. It keeps its place while nothing covers it: a plate that follows a rocking raft cannot be read. The edge stays for who is out of view, and there the plate goes on following their direction, as the arrows do.
2. **The same place means one island or one crossing.** `Crossing.ridden_by` tells who rides with whom. Somebody in another place (still ashore, at sea, waiting on the next shore) reads the phrase in the notice row, as `sin-llamada` decided, and the two rules ask the same question, so no phrase falls between them. The question is asked again while the plate is up. When all have gone to another place together the phrase goes, as every bubble does then (`fall_silent`): it was about the place left behind. When only one of the two has gone and half of its time was still to come, it moves to the notice row: "¡Espérate!" from the sand is for whoever is just pushing off. Whoever watches a teammate sees with that teammate's eyes: a dead player watching the raft reads what is said on it. As a crab they see with their own.
3. **Lists do not hide a cry.** A list, a trade and a sign leave the world on show, and the danger with it. The plates keep clear of them. Spots on the ground ("¡Mira!") stay hidden then, as before: nothing is lost by seeing them a moment later.
4. **A phrase from the wheel against a thought.** `una-vuelta-mas` lets a player's own line take its place from the friends'. A phrase somebody pressed a key for is kept out of that. The own line is still always drawn. The order must be one for all: with "before by age, except" for each pair, a thought, a phrase and an own line each made room for another of the three and went round for as long as they lasted. So while an own line needs the room, a friend's thoughts come after everything else, and the rest go by age.
5. **The plate remembers.** Whether the bubble had room is asked of the phrase's own bubble while it is up, and then stays as it was. A later line of the same friend that finds no room does not bring back a phrase that was read.
6. **The tide's time before its words.** Beside the teammates' window there are 86 px. The numbers are what the window is for, and the step was said aloud when it came, so the words shrink to "Marea". Two rows would have covered the needle's place, and moving the teammates' window would have moved it for every run because of one island.
7. **La captura.** Its scene keeps the wheel on show, so that captives can talk, and hid what the wheel says when it needed a plate. The plates stay now, clear of the black bars and of the window of whoever speaks. The same two are now in the way of any line said there: with the HUD's own windows out of the way, words could stand behind a bar.
8. **Read means read.** Whether a friend's line was read here is not known when it is born: they walk behind a window, or out of it. The bubble counts how long it has been drawn, and the line is remembered once that is enough to be understood (`acaba-de-decirlo`'s share).
9. **What stays by design.** A hidden line's time runs. A line of company that found no room until its end is lost, and it is not said again: a queue of old complaints would be worse. A hurt friend's name half past the picture's edge is still drawn, because their arrow comes only once their feet have left it.

## Numbers

One look of `words_watch` is `--every` seconds of the run, not a frame. The numbers written in `una-vuelta-mas` were of looks half a second apart.

Whole runs with a friend's phrase every six seconds, four looks a second. A look counts once for each phrase that is up: read over its speaker, on a plate, or nowhere.

| Run | Phrases | Over the speaker | On a plate | Nowhere |
| --- | --- | --- | --- | --- |
| Before: seed 5, four players, Spanish | 310 | 3350 | 1224 | 46 |
| After: seed 5, four players, Spanish | 564 | 3491 | 2789 | 1 |
| After: seed 12, three players, English, large letters | 279 | 1971 | 1266 | 0 |

(Main moved between the two runs of seed 5, so the second lasted longer.) The one look that was left had the speaker's feet a few pixels under the picture, with the bubble in it; since then the bubble alone is enough there. The tide's countdown was cut by the teammates' window for 19 seconds of the first run and for none of the later ones. What still lasts is somebody's name at the picture's side: a hurt friend who lay down with half of their name past it kept it so for 107 seconds.

## Risks

- A plate over the sea near the raft can cover a fin. It is four seconds, and the plate is the word about that fin.
