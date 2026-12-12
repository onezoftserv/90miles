# Design: dayana

## Shape

Dayana rides on Papo's framework (`papo`): `CompanionKeeper` (host record, RPCs), `CompanionBody` (synced puppet), `CompanionFollow`, `CompanionVitals`, `CompanionSkill`, the badge contract and the ending slots. What she adds is small:

- **`CompanionLot`**: a pure, seeded plan of which companions stand in a run, and where.
- **Statuses in play**: the `CompanionStatusData` the data model already had, now synced on the body and read by the walk, the boarding, the skill and the talk point.
- **A rest heal**: one call in `RestKeeper`.

## Decisions

1. **Where she stands.** Decided: on a reef cay (rule `chain_ids = [reef_traps]`), on one island of 3 to 5 picked from the run seed, a few tiles from the landing (no POI), because the character is "found on a reef island". Island 6 is left out so she is met with a night or two of healing still ahead. The reef chain is the only generated chain, and island 2 is kept for El Chino (next change).
2. **The lot, not a roll per island.** Decided: a run-level plan (`CompanionLot.plan`), because `docs/CHARACTERS.md` asks for one to three companions a run, and a roll on every island that fits would either always stand her on island 3 or stand her twice. Each companion in the lot rolls its rule's `chance` and picks one island of its range from `sha256("<seed>|<id>|companion|lot")` and `…|island`. This is never `hash()` or the engine's random numbers, so every peer and a restart get the same plan. When none rolls, the one whose draw came nearest its chance stands anyway, so a run always meets one. At most 3 stand, the nearest first.
3. **Who is in the lot.** Decided: a companion's first ON_GENERATE rule, when it names no route, because Papo's appearance is already the wreck's roll (`papo` decision 2), so he stays out and adds to the count on top. With only Dayana in the lot she stands in every run. Once El Chino joins it, a run meets one or both of them, plus Papo when the wreck rolls: 1 to 3. "Rolled from chains not yet used for a companion" is honoured by giving each companion its own chain or island (reef cays for her, the coast cay for him), since only one chain is built.
4. **Chance 0.6.** Decided: the value `NpcSpawnRuleData` already documents for her ("dayana 0.6"). With the lot's floor she stands in about 2 runs in 3 once El Chino is in (`el-chino`).
5. **The ankle is a status.** Decided: her block's `initial_status_ids = [tobillo]`, a `CompanionStatusData` with walk ×0.5, `carried_on_crossings`, and cure items `aloe` + `cloth`, because the data model was built for exactly this (`companion_status_data.gd` cites her). The body syncs its status ids (`statuses`, a PackedStringArray), so the badge and the prompt read them on every peer.
6. **Aloe and a bandage.** Decided: `aloe` + `cloth`. Aloe exists. There is no bandage item, and the nearest existing piece is the rag, whose own description says "pa' guantes, vendas o un parche". A bandage item would be a recipe of rags with no other use yet.
7. **"Cannot walk fast".** Decided: while a status slows her (walk factor under 1) she walks at the product of the factors and never runs (`CompanionVitals.walk_factor`, `can_run`), because "cannot walk fast" means both. A player who walks off leaves her behind on the island until they wait, which is the need.
8. **"Carried on crossings".** Decided: read as needing a seat. A carried companion rides a raft, boat or seat as any companion does (her one seat counts on Vieja), but a swimmers' route (`PER_SWIMMER`: the swim, the dolphins) never takes her, because nobody swims a balsera with a broken ankle across. Her seats are not doubled: the turtle's two seats already make the choice hard enough.
9. **The cure through her talk point.** Decided: holding one of the cure items over her shows "Entablillarle el tobillo a Dayana", as Papo's flask does, because the give button is about players and a solo player sees the act named. The hold takes one of each cure item from that player's inventory, or nothing with a line that names what is missing ("Sábila pa' la hinchazón y un trapo pa' amarrarlo"). The host checks the inventory it keeps; a client never reports one.
10. **The badge.** Decided: unchanged order, so it says "No puede caminar" (CARRY) while the ankle is active, because the spec puts the carried status first and it is literally true. Her join line and her `cure_missing` line name the aloe and the rag.
11. **Her skill works while hurt.** Decided: `disables_skills = false`, because she is splinting her own ankle when found: a nurse on one foot still nurses. The cure buys speed and crossings, not the heal. `CompanionSkill` now skips any companion whose active status sets `disables_skills`, so the field means what it says for the next ones.
12. **The heal: per night and per rest.** Decided: HEAL_PER_NIGHT ADD 30 (a `ModifierData` in her block, scope PARTY), given to a resting player within her `skill_range_tiles` (6) at 30 / `full_night_s` per second of rest. So a full night asleep beside her is +30, and a siesta beside her heals at the same rate for its length. This is "+health per night" and "per rest" with one number. It runs in `RestKeeper._step_peer` on the host, on the sped-up sleeping time like everything else. The range is 6 tiles, wider than Papo's 4, because a camp round a fire is about that wide (fire radius 5).
13. **Only players heal.** Decided: her heal is for players, not other companions, because Papo's health already regenerates while he has water and no companion takes wounds in v1 (only thirst). Recorded as follow-up 6.1.
14. **Company.** Decided: a new `CompanionData.aura_id`, the aura a companion with no flask carries while alive (hers: `company`), because a balsera beside you at night is company, and Papo's company came from his flask. `CompanionVitals.aura_of` keeps Papo's flask auras first.
15. **Meters.** Decided: Papo's simplified model with her block's defaults (thirst ×1, health regen 0.05/s, −0.5/s parched), no flask. She drinks nothing the party gives her in v1. Her water is the party's problem only through her badge's "Tiene sed" once parched, and she can die of thirst as Papo can.
16. **Ending slots.** Decided: `ending_todos.tres` gains one slot line, `phone`, after the head count ("Esta vez la cuenta da"), because calling the families is what comes after counting heads on the beach. With nobody filling it, Todos reads as before. Lost, she fills *Los que llegamos*' existing `empty_chair` slot. Adding a slot line to an ending file is the one edit a new companion's scene needs; Papo's lines are untouched.
17. **Flags.** Decided: `companion_dayana_alive` and `companion_dayana_left_behind`, the same keeper code as Papo's, declared in her `ending_flags`.
18. **Art.** Decided: composed from the tracked MetroCity people parts (`body_woman`, skin row 0, `outfit_tee_shorts`, `hair_5`) with a scrubs-teal clothing ramp from the master palette (light periwinkle, viking teal, venice blue, valhalla). No new pixels.
19. **Voice.** Decided: blunt, clinical, funny about blood, swearing at wounds and never at people (CHARACTERS). Her greeting (the ankle, the eight eggs), the deal (aloe and a rag for looking after you), four chat lines, among them an invented hospital sign («La salud del pueblo es lo primero») whose satire is of the system and quotes nobody real, the cure lines and two libreta lines. Swearing lines carry soft variants.
20. **Run bot.** Decided: no bot rule. Her standing figure is one more standing NPC beside the landing, and she joins only on a talk the bot never makes.

## Reference games

`reference/` is cloned. Ideas and structure only; nothing copied.

- **Shattered Pixel Dungeon**, `actors/buffs/Regeneration.java`, `act`: health comes back over time, faster or slower by what the hero carries. Borrowed: a heal measured as a rate over rest time, not a lump at dawn. Rejected: regeneration while walking about (ours needs rest beside her).
- **Brogue CE**, `src/brogue/Globals.c`, the monster catalogue's `BOLT_HEALING` casters (a priestess, a totem) heal their allies. Borrowed: a party member whose skill is to heal the others. Rejected: a targeted bolt, and healing foes.
- **DCSS**, `crawl-ref/source/mon-cast.cc`, `SPELL_HEAL_OTHER`: a monster heals a wounded ally in range. Borrowed: range matters, so the party sleeps near her. Rejected: per-cast healing dice.
- **Brogue CE**, `src/brogue/Time.c`, `currentStealthRange`: halved after resting (`justRested`), i.e. rest has a cost elsewhere. Rejected for her: our rest's cost is the night and the fire already.
- **Brogue CE**, `src/brogue/Movement.c`, `freeCaptive`: one act turns a captive into an ally. Borrowed again from `papo`: one talk and she joins, hurt as she is.
- **Don't Starve Together**, wiki pages *Tent* and *Health*: sleeping in shelter restores health over the night at another meter's cost. Borrowed: rest beside the nurse turns the night into health; the cost stays ours (the fire, the patrols, the thirst). Rejected: the tent's numbers. Our own notes in `docs/REFERENCE_DST.md` ("Health, healing and sleep") flagged "sleep heals" as a survival-meters idea. Dayana is where it lands, as a companion skill rather than a base rule.
- **Don't Starve Together**, wiki page *Chester*: a follower that comes along and has to be kept up with. Borrowed: a slow follower you wait for. Rejected: carrying the party's things.

## Risks

- A player who outpaces her leaves her behind on a crossing they start far from her. The boarding radius and the badge make it visible, as for Papo.
- She stands in every run until El Chino joins the lot. That is the intended floor of one companion a run.
- A party that never finds both aloe and a rag keeps her slow and off every swim. That is the need.
