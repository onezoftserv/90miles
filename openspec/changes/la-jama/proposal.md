# Proposal: la-jama

## Why

The eight companions each carry one need of their own (Papo's flask, Dayana's ankle, El Chino's fear of a night fire, Yusnavy's arm, Tania and the squads, Marisol's swim, Alfredo's pills, Tomás and the last island), and thirst and health under it, but nobody eats. `CompanionData.consumption_mult` ("Share of a normal ration (Yunior 0.5)") has been data with no reader since the companions were built, and CHARACTERS.md gives Yunior half rations and has him attach "to whoever feeds him first". The owner listed "companions with full needs" among the big v1 pieces still missing (2026-12-13). A companion is another mouth on the raft: the party shares its food or loses them.

## What Changes

- **Hunger.** Every companion with meters has a hunger meter, 0 to 100, as the players have, draining at the players' base rate times its block's share of a ration (`consumption_mult`: Marisol eats for two, ×1.25; Tomás at 80 eats little, ×0.75; the rest ×1). It waits at sea, as thirst does.
- **Starving.** At 0 hunger it loses 0.1 health a second (a full 100 in under 17 minutes) and heals nothing; with food it heals as before.
- **Feeding.** A player holding food beside a hungry companion gets "Darle de comer a <name>"; the hold hands one over and its hunger rises by what the food gives a player. It turns down food when it is nearly full (90 or more), spoiled food, an unknown plant nobody has named, and food that can poison or hurt (raw fish, raw crab), each with its own line.
- **It says so.** The badge's need line reads "Tiene hambre" at hunger 30 or less (after thirst, before wounds), and a thin hunger bar sits beside the thirst bar. Crossing that line, the companion calls out once over its head, and a talk while hungry says so too.
- **Lines.** Each of the eight gets handwritten lines in its own voice, Spanish and English (softened where it swears): hungry, fed, full and refusing.

## Capabilities

### Modified Capabilities
- `npcs-dialogue`: MODIFIED "The companion state contract" (hunger), "What a companion needs" (food); ADDED "A companion's hunger", "Feeding a companion", "What a companion will not eat", "A hungry companion says so".
- `ui-shell`: MODIFIED "Companion badges" (the hunger bar beside the thirst bar).

## Impact

- Data: `CompanionData` gains `start_hunger`, `starved_health_per_s` and `fed_full_at`, and `consumption_mult` is read (`marisol.tres` 1.25, `tomas.tres` 0.75); `companion_badge_tuning.tres` gains `hunger_need_at`, the hunger bar's colour and the word "Tiene hambre"; the feed prompt in `hud_text.tres`; four new states in each of the eight companions' `dialogue/<id>_talk.tres`.
- Code: `CompanionState.hunger` (contract key `hunger`), `CompanionVitals` (the drain, starving, what a food gives, what it refuses), `CompanionNeed.Kind.FOOD`, `CompanionBody` syncs `hunger`, `CompanionKeeper` (the feed prompt, the hold, the call-out), `CompanionBadge` (the bar).
- Tests: `test_la_jama.gd` (the meter, starving, the food rules, the need, the badge), `test_la_jama_solo.gd` (exactly 1 player, offline, through the real shell: a companion gets hungry, says so, is fed and refuses), `test_la_jama_net.gd` (a client sees the hunger and feeds through the host). The companion suites follow the new key where they compare whole states.
- The run bot never talks to NPCs, so no companion joins its runs and its bands do not move.

## Solo

Feeding needs no teammate: a lone player feeds their companions from their own food, with the same prompt and hold. `test_la_jama_solo.gd` runs with exactly 1 player, offline.
