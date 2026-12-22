## Why

A run hears four or more people ask for something, each once, in a talk that closes (`docs/reviews/2026-12-22-companions-quests-endings-review.md`, finding 2). Ask Ramón again and he answers with one of four rotating lines, some of which do not say what or how many. Every favour in the game has journal text in both languages, and no screen has ever shown it.

## What Changes

- The libreta page gets "Lo que te pidieron", under the ways off: what each person here, or travelling along, asked this player for and still needs, with how much of it is carried.
- A companion's hurt that things cure is listed too (Dayana's ankle: aloe and a rag).
- Ramón's photo is listed once it is in the bag.
- What is done, or was asked by someone left behind, goes away.

## Impact

- Specs: `libreta`, `npcs-dialogue`.
- Code: `encargos.gd` (new, reads only), `npc_keeper.gd`, `npc_talk.gd`, `favour_lays.gd`, `libreta_page.gd`, `hud_text.tres`.
