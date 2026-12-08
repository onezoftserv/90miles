# Proposal: first-voices

## Why

La travesía gave the run a spine (90 miles, six islands) and a notebook, but nobody in it speaks except the patrol captain, and only when the run goes wrong. The story audit of 2026-12-07 asked for one voice the player meets on a good day. The reef chain already promises him: its description and the lobster traps POI both say half the traps are Ramón's. The owner asked (2026-12-08) for the redesign to keep being built without waiting for answers, so this change makes the calls and lists them for review.

`openspec/specs/npcs-dialogue` describes the whole system (AI lines, quests, trust, companions, found texts). This change builds the smallest piece of it that puts a person on the journey: one standing NPC, handwritten, with one favour.

## What Changes

- **Ramón stands on the first reef.** On island 3, the first `reef_traps` reef of the journey, the host places Ramón beside the lobster traps POI (beside the landing when the island has no such POI), and every peer sees him. He does not move, has no meters and is in no group that creatures, patrols or the capture rules read. He is an `NpcData` file with one spawn rule; his figure is composed from the tracked people parts with his own clothing ramp.
- **Talking.** A held interact on him ("Hablar con Ramón") opens a talk panel on the HUD of the player who talked: the capture scene's card, portrait and pacing, local, pausing nothing. The first meeting plays 7 lines: who he is, the traps, the blue raft with a boy who left three years ago, and a favour. Later talks rotate 7 short lines, each followed by a closing line.
- **One favour.** He asks for 2 driftwood to mend a trap. A player who has met him and holds it sees "Darle la madera a Ramón"; the host takes the wood from that player and pays 1 lobster and 2 rope, once per run for the whole party. Without the wood he closes with "Con eso no arreglo ni una jaula de grillos." After the favour his closing line is a thank-you.
- **He marks the story.** After a player's first talk, that player's libreta gains one line about him, from a pool of 3 picked by the run seed and the player's slot.
- **Data.** `game/resources/npcs/ramon.tres`, `game/resources/dialogue/ramon_talk.tres` (23 spoken lines and the 2 prompt forms, Spanish with English beside) and `ramon_libreta.tres` (3 lines), `game/scenes/npc/looks/ramon.tres`. Lines, the favour's cost and reward, the island and the POI are content edits.

## Solo

Everything works and is tested with exactly 1 player, offline. One player meets him, hears every line, does the favour alone (the reef's own beach holds the driftwood) and gets the libreta line. Nothing here needs a teammate. In co-op the favour is shared: done once, by any one player, for the party.

## Capabilities

- Modified: `npcs-dialogue` (ADDED requirements: a standing NPC, the talk panel, talk order, the favour, the libreta line).
- Touched, not respecified: `libreta` gains a public `write_note` (an extra line that is not an island's own line).

## Impact

- New: `game/scripts/npc/` (keeper, talk state, placement, look), `game/scenes/npc/` (the NPC scene, the talk panel, his look).
- Hooks outside the new files: two lines in `scenes/shell/game_shell.gd` (attach the keeper, open its panel), `Libreta.write_note`, `Libreta.has_note` and one condition in `Libreta.has_entry`, `LibretaKeeper.note`.
- Not here: the "¿Tú otra vez?" memory across runs, trust, AI lines, the quests in `docs/CHARACTERS.md` (*Las nasas*, *La foto*, *El trato*), his boat, companions, choices in dialogue, voice clips, an NPC that walks. No autoload is added and `game/` still does not depend on `backend/`.
