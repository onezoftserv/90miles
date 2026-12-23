> v2. Not to be built before 1.5 is out (`docs/v2/new-content.md`, part 1). It needs `vecinos-de-mar` built. Written on 2026-12-22 against main plus #529, #539 and #541; check the file names again before starting.

## Why

The eight neighbours of `vecinos-de-mar` are met once and gone. The nicest thing a sea full of strangers can do is bring one of them back. Two of the plan's ten do that: a couple in a rowboat who take your advice and wait for you on the next beach to complain about it, and a bottle that answers. The second has been promised since the first design (`docs/ISLANDS.md`, set piece 6: "a reply to a note you wrote") and never built, because it was going to need AI. It does not: the question is a form with two boxes.

## What Changes

- **Two more neighbours**, `bote` and `correo`, on the same terms as the eight: the run's number deals them, 15 seconds alongside, a one-second hold at the rail, no harm in saying nothing.
- **The two in the rowboat.** She says north is that way; he says that is what she said yesterday. You side with one of them. On the next island they are both standing on the sand, each with a side of the story. Apologize and there is a can of food in it, because with the argument nobody had lunch. Tell them they are both right and they agree on something for the first time in eleven years, which is worth 10 Ánimo to everybody near.
- **The bottle that answers.** It holds a form: "Is anybody there? Check yes or no." You check yes or no and back it goes. The answer is already lying on the next beach when you land. Read it, and there is one more on the island after. Whoever writes is never seen.
- **Two small rules that were missing:** a person may wait for a run flag to stand on an island, as a found page already does; and a found page may lie by the landing and not only beside a point of interest.
- **Solo:** the same in every way; one player answers, is waited for and reads. **With friends**, the answer given at sea is the raft's, so all four are to blame for it on the beach.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `crossing`: ADDED "Two neighbours who come back".
- `npcs-dialogue`: ADDED "An NPC who waits for a run flag", "The two from the rowboat ashore".
- `crafting-inventory`: ADDED "A found page by the landing", "The bottle that answers".
- `art-pass`: ADDED "The looks of the two who come back".

## Impact

- New: `resources/vecinos/bote.tres` and `correo.tres`, `resources/npcs/la_del_bote.tres` and `el_del_bote.tres` with their looks, `resources/dialogue/la_del_bote_talk.tres`, `el_del_bote_talk.tres` and their libreta pools, `resources/items/respuesta_mar.tres` and `respuesta_mar_2.tres`. The drawings are done (`docs/v2/art/vecinos-que-vuelven.md`): one sheet for the rowboat and the bottle, two heads and an undershirt, a gesture each, two item icons.
- Changed: `scripts/crossing/vecino_tuning.gd` and `crossing_vecino.gd` (a second voice; one more flag an answer sets), `scenes/crossing/crossing_vecino_look.gd` (the boat that goes round, the row of the answer, a second speaker), `scenes/ui/speech_bubble.gd` (a bubble over another one finds its room again), `scenes/npc/npc.gd` and `scripts/npc/npc_look_data.gd` (a gesture for who stands and waits), `scenes/ui/interact_prompt.gd` (a prompt's own height), `scripts/data/npc_spawn_rule_data.gd` and `scripts/npc/npc_keeper.gd` (`while_flag`), `scripts/crafting/found_pages.gd` and `found_page.gd` (no point of interest means the landing), `resources/found_pages.tres`, `resources/dialogue/vecinos.tres`, `resources/npcs/vecinos.tres`, `docs/ISLANDS.md`, `docs/CHARACTERS.md`.
- No crossing's length, no island's shape and no other pick-up changes.
- About 850 lines: 150 of code, 380 of data, 250 of tests, 70 of documents.
- One run in ten that had one of the eight now has one of these two; the others keep theirs. Raises the seed's version ("the series", `docs/v2/daily-seeds-challenges.md`) if that exists by then.
