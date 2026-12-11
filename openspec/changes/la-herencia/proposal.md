# Proposal: la-herencia

## Why

`la-practica` made skills grow inside a run, and says "carry-over between runs is untouched and still unbuilt". `docs/GAME_DESIGN.md` §14 keeps 50% of the skill XP a run earned after a death and all of it after a win, never past level 3, and keeps recipes learned from NPCs. Third piece of the between-runs layer (plan in `la-experiencia`'s design.md).

## What Changes

- **Skills carry.** At a run's end each peer reads its own player's practice: per skill, the XP earned past the run's start (the carry, or the background's own start, whichever was larger) is kept at 50% after a loss and 100% after a landing (rounded down), added to what the profile carried, never past level 3 (60 XP). Saved in `user://perfil.cfg` (`herencia`).
- **Recipes carry.** Recipes a run taught (an NPC's favour, a found text) are kept for good and known from the next run's start. A loan (el-manual) is not.
- **Bringing them.** When the player appears, the profile's XP row and recipes travel with the keepsakes in one message (`CoopSession.ask_carried`, replacing los-recuerdos' `ask_keepsakes`); the host clamps the row (`Practica.carry`: a malformed row is dropped, XP never past level 3 nor the skill's cap) and teaches the recipes through `Oficio.learn`, which drops ids that are no recipe.
- **Shown.** The summary says "Lo aprendido se queda: Con 1 · Pes 2."; the Recuerdos page shows "Lo aprendido: …" and "Recetas aprendidas: n".
- Numbers in `experiencia_tuning.tres` (`carry_share_loss`, `carry_share_win`, `carry_cap_level`).

Not in this change: plants identified, escape routes, NPC trust and map knowledge (§14's table) need systems that do not keep them per run yet.

## Solo

`test_la_herencia.gd`: a Pescador alone, three runs in one shell (loss, loss, landing), the cap, a taught recipe, the page. `test_la_herencia_net.gd`: host and client over ENet, the client's keepsakes, XP and recipes applied on the host.

## Capabilities

- Modified: `endings-progression` ("Experiencia carry-over").

## Impact

- New: `game/scripts/run/herencia.gd`, `test_la_herencia.gd`, `test_la_herencia_net.gd`.
- Changed: `practica.gd` (`carry`, `start_xp`), `perfil.gd`, `experiencia_tuning.gd` and `.tres`, `recuerdos_keeper.gd`, `coop_session.gd` (the bring message), `run_summary.gd`, `summary_screen.gd`, `recuerdos_screen.gd`.
