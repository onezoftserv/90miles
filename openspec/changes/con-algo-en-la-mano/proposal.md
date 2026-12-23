# con-algo-en-la-mano: the bench asks for something to begin with, the raft says where to board, and a camp answers at any of its people

## Why

A third play of the first two islands as somebody new, in English, on the version with everything of 2026-12-23 in it. Three things still answered with silence:

- The bench's list showed "Fogata" and "Recogedor de lluvia" bright with nothing in the bag, while every other row was gray. Choosing one laid an empty site at the player's feet, right in front of the bench. From there E was the site's for good, the bench did not answer any more, and nothing takes an empty site away. Chosen again, the row was still bright and said "Eso ya está en obra."
- On a whole raft, at night, the goal said "Zarpar pa'l cayo". Everywhere on the land side of the raft E was "Arreglar la balsa": the launch answers only to whoever stands on the raft, six cells of the thirty-eight round it, and nothing said so.
- On the second cay two people shout "¡Eh, familia! ¡Pa'cá, pa'cá!". The nearest of them, drawn like the other, gave nothing: only the one who talks answered, two tiles on. A camp has up to three people, the farthest six tiles from the one who talks.

## What Changes

- At the bench, a build with nothing for it in the bag is dimmed and refused with "Te faltan materiales.", as every other row is, and so is one whose site already lies unfinished ("Eso ya está en obra."). One stick is enough to begin a fire: a site is still filled bit by bit, by one player or by several.
- While the goal is to set off, the prompt of the raft's work adds "Pa' zarpar, súbete a la balsa." ("To set off, get on the raft.").
- The player's guide said to stand beside the raft and hold E to leave. It says to step onto it, in both languages.
- A camp's talk answers at any of its people who stands in their place, with the prompt over that one; the talk, its choices and its trade go on from there.

## Capabilities

### New Requirements

- `inventory-hud`: "The land side says where she sails from".
- `npcs-dialogue`: "A camp answers at any of its people".

### Modified Requirements

- `inventory-hud`: "Choosing a recipe".

## Impact

- `CraftList`, `Crafter.can_begin`; `InteractPrompt.board_lines`, `hud_text.tres`; `TalkPoint` (new, in `npc.tscn`), `BalseroMate.is_home`, `NpcBody.gap`, asked by the talk panel, the hold panels, the choices and the trade.
- Nothing new is sent between peers. The host still lays any site it is asked for: the refusal is the list's, for whoever stands at it.
