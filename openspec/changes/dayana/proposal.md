# Proposal: dayana

## Why

Papo (`papo`) is the only companion, and he only stands where the wreck rolls, so many runs meet nobody and *Todos* stays out of reach. `docs/CHARACTERS.md` lists Dayana next ("Dayana — AI"): a nurse found on a reef island with a broken ankle she is splinting herself. Her skill heals the party, and her need (aloe and a bandage, carried on crossings until then) is the first companion status in play. The data model has had both waiting since `content-data`: `CompanionStatusData` (walk factor, carried on crossings, cure items, disables skills) and `ModifierData.Stat.HEAL_PER_NIGHT`. The badge already words the status needs ("No puede caminar", "Pide %s"). This change builds her on Papo's framework and generalises only what she needs.

## What Changes

- **Dayana is content** (`resources/npcs/dayana.tres`, `dialogue/dayana_talk.tres`, `dialogue/dayana_libreta.tres`, `scenes/npc/looks/dayana.tres`): 29, a nurse from Holguín. Her companion block holds no flask, the company aura (`CompanionData.aura_id`, new), HEAL_PER_NIGHT +30 within 6 tiles, one seat, and her `tobillo` status (met with it: walk ×0.5, carried on crossings, cured by `aloe` + `cloth`). Two ending roles. Her look is composed from the people parts with a scrubs-teal clothing ramp.
- **The companion lot** (`CompanionLot`, pure): which companions stand this run and on which island. A companion takes part through its first spawn rule when that rule names no route (Papo's wreck stays his own roll). Each rolls its rule's `chance` from sha256 of the run seed and its id, and picks one island of its range. When none rolls, the nearest stands anyway, so a run always meets at least one, and at most 3 stand. `NpcKeeper._place_all` honours it. Dayana: reef cays (chain `reef_traps`), islands 3 to 5, chance 0.6.
- **Statuses in play**: `CompanionBody` syncs its active status ids. `CompanionVitals` gains `walk_factor`, `can_run`, `carried`, `skills_on` and `status_cured_by`. The keeper walks a slowed companion at her factor and never runs her. `CompanionKeeper.may_ride` takes the state: a carried companion is never taken by a swimmers' route. `CompanionSkill` skips a companion whose status turns its skills off.
- **The cure**: a player holding one of a status's cure items gets "Entablillarle el tobillo a Dayana" on her. The hold takes one of each cure item and clears the status (`cured` lines), or takes nothing and says what is missing (`cure_missing`).
- **The skill**: a player resting (siesta or night sleep) within her range gains health at HEAL_PER_NIGHT / `full_night_s` per second (`RestKeeper._heal`, `CompanionSkill.heal_per_night_at`): a full night beside her is +30.
- **The ending**: `ending_todos.tres` gains a `phone` slot after the head count: Dayana arrived borrows a phone on the pier and calls everyone's family. Lost, her rag and aloe lie on the empty chair in *Los que llegamos*.

## Solo

One offline player meets her on the reef cay the lot picks, keeps her, splints her ankle with the aloe and a rag they find, sleeps beside her for health, rafts across with her and lands with her: *Todos*. A swim before the splint leaves her behind. `test_dayana_solo.gd` plays all of it through the real shell on the real reef, and her death. `test_dayana.gd` holds the pure rules and the lot. `test_dayana_net.gd` checks a client's talk, her status and its cure on every peer, the heal read from the synced body, and a joiner.

## Out of scope

- El Chino (the next change, `el-chino`), Marisol and the rest.
- Healing companions (her heal is for players), and a status that heals with a night's rest.
- Drawing a carried companion on the deck.
- AI lines (handwritten in v1).
