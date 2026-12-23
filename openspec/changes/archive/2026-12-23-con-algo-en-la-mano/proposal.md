# con-algo-en-la-mano: the bench asks for something to begin with, the raft says where she sails from, and a camp answers at any of its people

## Why

A third play of the first two islands as somebody new, in English, on the version with everything of 2026-12-23 in it. Three things still answered with silence:

- The bench's list showed "Fogata" and "Recogedor de lluvia" bright with nothing in the bag, while every other row was gray. Choosing one laid an empty site at the player's feet, right in front of the bench. From there E was the site's for good, the bench did not answer any more, and nothing takes an empty site away. Chosen again, the row was still bright and said "Eso ya está en obra."
- On a whole raft, at night, the goal said "Zarpar pa'l cayo". On most of the raft, and everywhere on her land side, E was "Arreglar la balsa": the launch answers only round her own cell, one to four of the eighteen she is drawn on (25 generated islands), and nothing said so.
- On the second cay two people shout "¡Eh, familia! ¡Pa'cá, pa'cá!". The nearest of them, drawn like the other, gave nothing: only the one who talks answered, two tiles on. A camp has up to three people, the farthest six tiles from the one who talks.

## What Changes

- At the bench, a build with nothing for it in the bag is dimmed and refused with "Te faltan materiales.", as every other row is, and so is one whose site already lies unfinished ("Eso ya está en obra."). One stick is enough to begin a fire: a site is still filled bit by bit, by one player or by several.
- While the goal is to set off, the prompt of the raft's work, and of a job on her that the player has nothing for, says which way the launch is from where they stand: "Pa' zarpar, párate más al este." ("To set off, stand farther east.").
- The player's guide said to stand beside the raft and hold E to leave. It says to stand on her, that she sails from one end only and that the prompt tells which, in both languages.
- A camp's talk answers at any of its people who stands in their place, with the prompt over that one; the talk, its choices and its trade go on from there, the player looks at that one, what does not fit in the bag lies at that one's feet, and nobody of the camp walks off for a coconut while a player is beside them. Who joins while one of them is out sees them out.
- Whoever the guard leads away reads no prompt: it offered them work they could not do.

## Capabilities

### New Requirements

- `inventory-hud`: "The raft's work says where she sails from".
- `npcs-dialogue`: "A camp answers at any of its people".

### Modified Requirements

- `inventory-hud`: "Choosing a recipe", "Crafting list contents".
- `crafting-inventory`: "Workbench".
- `npcs-dialogue`: "The other balseros compete", "Talking to a standing NPC", "Paying with what you hold out", "One favour", "Later favours", "Choices in a talk" (the pending `felo-y-el-tareco`, which restates the last one, says the same).
- `coop-networking`: "The other balseros on every peer".

## Impact

- `CraftList`, `Crafter.can_begin`; `InteractPrompt.board_lines`, `hud_text.tres`; `TalkPoint` (new, in `npc.tscn`), `BalseroMate.is_home`, `NpcBody.gap`, asked by the talk panel, the hold panels, the choices and the trade; `BodyTask` and `WorkShown`, which ask where the thing is nearest the player; `BalserosKeeper`.
- A joiner is sent the trip a mate is on, with the message every peer already gets for it. Nothing else new is sent between peers. The host still lays any site it is asked for: the refusal is the list's, for whoever stands at it.
