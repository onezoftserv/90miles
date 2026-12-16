# Proposal: seguir-la-aguja

## Why

`el-cayo-real` (2026-12-15) made the secret cay reachable: once the party carries the broken compass and the map without north, the crossing out of any journey island but the last lands on the cay, once a run. Two pieces of the secret-cay design stayed open (TASKS.md, secret cay): the *Seguir la aguja* departure choice, so the party can choose to follow the needle or keep to the journey, and the needle holding the cay's bearing at sea (today it hides once the carrier leaves the island). The run graph and a heading choice exist since `los-rumbos`, so the choice can ride on the arrow post the party already uses at forks.

## What Changes

- **The needle is a choice at the arrow post.** While the party carries both pieces on a journey island that is not the last and the cay is not yet visited, the arrow post stands (fork or not) and its first choice is *Seguir la aguja*; the islands the stop ahead offers follow. Unchosen, the needle is followed, as `el-cayo-real` does today. A hold turns the departure to the next choice, wrapping. The prompt and the words say "seguir la aguja" and never name the cay.
- **One choice for the island.** The host turns it, every peer hears it, and every crossing that leaves goes where it points; once a crossing has left, the choice holds (the heading's own hold). A departure turned away from the needle stays on the journey, and the needle is offered again on the next island while the cay waits.
- **The needle at sea.** At sea the broken compass shows only on a crossing bound for the cay, and there it holds still dead ahead, up the screen, where every vessel heads. On any other crossing it stays hidden, as today.
- **Co-op.** The turn is one reliable RPC from the host. A joiner hears the turned-away departures in the world state (`needle_declined`, island indexes), checked like every key.

## Capabilities

### Modified Capabilities

- `secret-cay`: MODIFIED "The crossing to the cay" (unless the party turned the departure away); ADDED "Seguir la aguja", "The needle at sea".

## Impact

- Code: `IslandTravel` (`needle_offered`, `needle_declined`, `departure_choices`, `choice_ahead`, `departure_choice`, `_turn_choice`, the `_choice_set` RPC, `declined_text`, the world state), `RumboKeeper` (stands for a choice ahead, looks again every 0.5 s), `RumboPost.heading_name`, `RumboWords` (the needle's words), `CompassNeedle` (at sea), `CoopSession.WORLD_STATE_TYPES` and `checked_world_state` (`needle_declined`).
- Data: `hud_text.tres` (`rumbo_needle`, `rumbo_held_needle`).
- Tests: `test_seguir_la_aguja_solo.gd` (1 player, offline, through the shell).
- Docs: `docs/ISLANDS.md` (the secret cay), `TASKS.md`.
- No new autoload, art or sound. Solo: the lone player turns the post and every rule is the same.
