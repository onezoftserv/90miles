## Context

None of the six was a wrong rule: each sentence was written for the usual case and is read in another one. The bed was tried at noon, the hurricane from the beach, the newcomer alone on the shore, the pages with short hints, the wrecked raft with no raft of one's own yet, the sleeping tip on keys where no hurricane comes.

## Reference games

- **DCSS**: borrowed. `delay.cc` ends a wait with what happened ("Done waiting.") and words each interruption by its cause; a sentence is chosen by the state it is read in, not once for the event.
- **Shattered Pixel Dungeon**: borrowed for the pages. `ui/GameLog.java` keeps a line until newer ones push it out and never by a clock that ignores its length.
- **Brogue CE**: borrowed for the pages. What must be read waits for the player (`REQUIRE_ACKNOWLEDGMENT`, `IO.c`). Rejected as it is: a key to go on would stop a game that runs in real time, so the time grows with the text instead.
- **Don't Starve Together** (wiki: Tent, Character quotes): borrowed. A character's words about a storm change once they are sheltered. The tent shows no hour at all; ours does, so it has to be the right day.

## Decisions

1. **"Mañana" is worked out from the clock, not kept.** The keeper holds only the hour of the day the bed lets go. It is tomorrow's when the clock on the screen has passed it since midnight. The game's own day turns at dawn (6:00), so both hours are counted from midnight first: whoever lies down at 5:30 reads "mañana" all day long, and whoever lies down at 22:30 only until midnight. The word goes by itself, on every peer.
2. **The hurricane's first line looks at the roof once**, when it starts, with the island's own test for shelter (`terrain.is_sheltered`), the one that decides the harm, and the tide keeper's for a pit that the sea will fill (`donde-se-lee`). The bystander's other lines stay.
3. **One line for the newcomer and not two.** Asking how far each friend is would need a number for "beside you". "Por aquí" is true at one step and at forty.
4. **`NoticePages.page_s(text)`** is the longer of 6 s and `HudNotice.read_s(text)`. The row already counts reading time for everything else, so there is one count and not two. Short pages keep their 6 s: players have learnt that pace.
5. **"Chaleco vacío" and not "balsa ajena".** "Ajena" is right and cold. The empty vest is what the place's own text looks at, and no window of the HUD speaks of vests.
6. **The sleeping tip asks for the storm by the same door as the sleep itself** (`_storm()`, which holds back the bed too). A hurricane warned is not a threat to whoever sleeps under a roof, so it is not added to `_threat()`, which would wake them.
