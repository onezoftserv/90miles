# Proposal: rutas-claras

## Why

The harsh review of 2026-12-12 (main 8edb713, reef-and-finale F4) found the escape routes invisible. Every alternative to the raft has rules the game never says out loud:

- the chain's route hints ("Al amanecer, si 'tá claro, los delfines pasan por la orilla", "Suéltala y dale tres pescaos") are data nothing reads;
- `IslandRoutes.start_for` refuses without a word: the dolphins with 70 energy, the fishing boat without a fire beside you, the boat that rolls a pass (40%) or was asked this hour, a launch the patrol sees. Its signals (`launch_seen`, `carrier_passed`, `route_discovered`) have no listeners;
- a tended carrier's prompt disappears for a player who does not carry what she wants, so nothing says Vieja wants three raw fish, or the wreck four nails, two resin and an oar or a drum.

You hold the boat's prompt by a fire and it sails on, and you cannot tell bad luck from a wrong step.

## What Changes

- **A found route's hint.** When the host finds a route on an island (the pod seen at dawn, Vieja in her net, the trade wind felt), every peer's notice row shows the hint of the island chain's row for it, a page of two rows at a time; a handmade island borrows the first chain row with a hint for that route.
- **A refused route says why.** The host works out the first rule that refuses the start and tells the sender, whose notice row shows it with the refusal sound: "Eso es al amanecer.", "Eso es con el día claro.", "Te falta energía: hace falta 75.", "Sin candela al lado no te ven.", "Te falta: prismáticos.", "Con sangrado, ni lo pienses.", "El barco siguió de largo.", "Ya siguió de largo. Prueba en otra hora.", "La lancha te vio zarpar.". An item that starts a route the island does not offer says "Aquí eso no sirve de na'." The raft's lashings refusal stays on its launch prompt.
- **A tended carrier says what it lacks.** Her prompt shows to everyone at every stage, with a line for the step under way: "Pescado crudo: 1/3" for a player carrying some, "Te falta pescado crudo: 1/3" for one carrying none. A hold with nothing she takes in hand says "Te falta: pescado crudo.".

## Solo

Works with exactly 1 player, offline: the host is the lone player, so its refusals and the found route reach its own HUD through the same session signals. 1-player tests in `test_rutas_claras.gd`.

## Capabilities

- Modified: `escape-routes` ("Tended carriers").
- Added: `escape-routes` ("A refused route says why", "A found route's hint"), `inventory-hud` ("A tended carrier says what it lacks").

## Impact

- Code: `RouteRefusal` (new, pure), `IslandRoutes` (refusals, `hint_of`, `receive_refusal`, `receive_found`, the chain id), `RouteSighting` (prompt for everyone, `can_care`, empty-handed hold), `RouteData.care_step_progress`, `InteractPrompt.care_lines`, `RouteWords` (new HUD node), `CoopSession` signals `route_refused` and `route_found`, `SandbarIsland` passes the chain.
- Data: `hud_text.tres` refusal and care lines.
- Tests: `test_rutas_claras.gd` (new); `test_turtle_route_solo.gd`, `test_wreck_repair_route_solo.gd` (the prompt shows to everyone).
