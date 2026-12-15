# Design: marisol

## Shape

Marisol rides on the companion framework (`papo`, `dayana`, `el-chino`, `yusnavy`, `tania`). She adds:

- **A placement field**: `NpcSpawnRuleData.stand_by_palm`.
- **A morale cost**: `CompanionData.left_behind_morale`, read when the party leaves a companion.
- **A refusal**: `CompanionKeeper.refuses` (a vessel off the list, or a swim it cannot make) and its call.
- **The sea**: what holds up a non-swimmer when the vessel breaks (`CrossingResult.tubes_left`, `floats_worn`; `IslandTravel.landed_results`; `CompanionKeeper._held_up`).
- **Companions in a capture**: `IslandTravel.party_moving`, and the keeper takes every companion along.
- **One capture entry**: data in `beat_la_captura.tres`.

## Decisions

1. **Where she stands.** Decided: under the sandbar's last palm in reading order (new pure field `NpcSpawnRuleData.stand_by_palm`; `NpcPlacement.cell_for` takes the free dry cell nearest it), island 1, because CHARACTERS says "found on a sandbar under a palm, rationing one coconut a day" and the sandbar is island 1. She is the only companion who can be met at the start, which suits her: her need (water for two, rafts only) shapes the run from the first crossing. An island with no palm falls back to the landing rule.
2. **Chances with five in the lot.** Decided: Marisol 0.25; Dayana and El Chino from 0.5 to 0.45; Yusnavy and Tania from 0.35 to 0.3, because the lot should keep meeting one or two companions in most runs and three in about a quarter. Over seeds 1 to 400: 172 runs of one, 127 of two, 101 of three; Dayana 177, El Chino 180, Yusnavy 141, Tania 128, Marisol 103 (both of the first two in 67). Seed 0 (the fixtures' default) does not stand her, so the sandbar tests keep their island. The bounds in `test_el_chino.gd`, `test_dayana.gd`, `test_yusnavy.gd` and `test_tania.gd` still hold; they gain dated comments.
3. **Her skill: the captain softens, in the scene's data.** Decided: `beat_la_captura` gains a first `open` entry, priority 10, whose conditions are the run flag `companion_marisol_alive` (set while she travels with the party, cleared when she is lost) and not `captura_marisol`. It is its own outcome: Rodríguez sees the belly, she speaks for the party, he releases it at the next island and the act says the boat was empty. Effects: `captura_previa`, `captura_marisol`, `TRAVEL_NEXT_ISLAND`. I checked: the only NPC who captures is Rodríguez (the scene), so "every NPC softens" is honestly this one scene; `NPC_IN_PARTY` is not built in `ConditionCheck`, and the alive flag says the same thing with no new code. "Once" is per run, on the first capture she is present for.
4. **Not on the final crossing.** Decided: a whole-party capture on the final crossing still ends the run as *Devuelto* (`CaptureOutcome`), because that route plays no scene and the brief allows the small version. Recorded as a limit, not a follow-up.
5. **Companions go with a capture's outcome.** Decided: when a capture's outcome moves the party (a release or a restart), every living companion on the island goes along and lands beside the first living player (`IslandTravel.party_moving`, emitted before the travel; `CompanionKeeper._carry_all`). Before this, the island change left them behind, which would make Marisol's own release cost her and the party's morale. The guards took everybody; that is also the honest reading for the other companions. A companion fled into the water (Tania) is taken out with the rest.
6. **Thirst.** Decided: x1.5 through the existing `thirst_drain_mult`, as Papo.
7. **She cannot swim at all.** Decided: `can_swim` false, so no swimmers' route takes her (the binoculars swim, the dolphins), as the framework already did. On islands companions never enter the water (`CompanionFollow` waits at the shore), so "in deep water" only happens at sea.
8. **The vessels she rides.** Decided: RAFT, BOAT and CAR (`allowed_vessels`), so the raft and its variants (the tarp sail, the Gulf Stream), the fishing boat and the wreck's launch take her, and the almendrón will when it floats. Not the turtle: it dives and dumps its riders (`dump_triggers`), and a woman who cannot swim does not ride a diving animal. Never the board, which dumps its rider.
9. **The launch warns, and she says why.** Decided: the launch prompt already names who would stay (`a-bordo`, `staying_names`). A companion standing within the boarding radius that refuses the vessel (`CompanionKeeper.refuses`: off its list, or a swim it cannot make) calls out its `refuse_vessel` line as the launch leaves, on every peer. A lack of room or a status is not a refusal, so it says nothing then.
10. **A broken vessel.** Decided: a companion who cannot swim, or must be carried (Dayana with her ankle), aboard a vessel that breaks is held up by a broken raft's inner tube that no rider clung to (`CrossingTuning.wreck_floats` minus the riders clinging, `el-salvavidas`) or by a living rider who wears a float of their own; one each, companions of that crossing in join order. With nothing left it drowns when the next island loads. The crossing reports both counts host-only (`CrossingResult.tubes_left`, `floats_worn`) and `IslandTravel.landed_results` keeps the results through the load. Companions have no body at sea (`a-bordo`), so this is decided at landing. In solo a broken raft keeps her (two tubes, one player); a full raft of four who all cling drowns her unless someone wears a float. A boat has no tubes.
11. **No climbing.** Decided: `can_climb` false is set, and nothing reads it, because nothing in the game climbs yet.
12. **Left behind.** Decided: every living player's morale changes by the block's `left_behind_morale` (-15) once, when the keeper leaves her behind (a launch without her, an island change, the landing). Morale is the meters' own and reaches each client through its sync. The ceiling (luto) is untouched: it is a weight, not a death.
13. **The baby's name.** Decided: Esteban, after his father, who did not come up. *Todos* gains a `baby` slot after the credits, so with El Chino and Tania the narrators finish and then the credits end in small print: "Esteban, como su papá. Nacido en tierra firme. Polizón de la balsa." Without her the slot adds nothing.
14. **Lost.** Decided: her coconut, one sip marked on it, on the other chair of *Los que llegamos* (`empty_chair`, any loss).
15. **Flags.** Decided: `companion_marisol_alive`, `companion_marisol_left_behind`, and `captura_marisol` for the spent softening.
16. **Art.** Decided: composed from the tracked MetroCity people parts (`body_woman`, skin row 2, `outfit_tee_shorts`, `hair_2`) with a green ramp from DB32 (light green, green, dark green-grey, valhalla). No new pixels; no pregnancy pixels either (the parts have none), recorded as an art follow-up in the description.
17. **Voice.** Decided: quiet, funny when she decides to be, the baby is *el polizón*. Satire hits the system (the polyclinic's advice, the ration book), never a real person. Rodríguez keeps his voice: Cuban in person, formal in the act.
18. **Run bot.** Decided: no bot rule. She stands on the sandbar and joins only on a talk the bot never makes.

## Reference games

`reference/` is cloned. Ideas and structure only; nothing copied.

- **Brogue CE**, `src/brogue/Movement.c`, `freeCaptive` and `becomeAllyWith`: a captive met in the dungeon becomes an ally when the player chooses to free it. Borrowed: a person found in place who joins on one talk. Rejected: shackles and the captive's own fighting.
- **Brogue CE**, `src/brogue/Monsters.c`, `monsterAvoids`: a creature that cannot swim treats deep water as forbidden ground. Borrowed: a companion who never enters the water and whose crossings must float. Rejected: dropping carried items in the water.
- **DCSS**, `crawl-ref/source/mon-place.cc`, `monster_habitable_grid`: whether a monster can live on a cell decides where it may go; non-amphibious monsters drown in deep water. Borrowed: drowning as the consequence of ending in deep water. Rejected: per-terrain habitability tables (ours is one flag on the block).
- **DCSS**, `crawl-ref/source/spl-goditem.cc`, `unpacifiable_reason` and the pacification speech: a hostile can be turned peaceful instead of fought. Borrowed: an enemy who lets you go for a reason other than force. Rejected: the power roll (hers works once, always).
- **Shattered Pixel Dungeon**, `actors/buffs/Hunger.java`: one drain on a fixed clock that every food answers. Borrowed: a companion's thirst as the same drain times a factor. Rejected: hunger states and starvation damage numbers.
- **Don't Starve Together**, wiki page *Sanity*: losing or abandoning things that matter drains a meter that everyone carries. Borrowed: a fixed morale hit to every player when the party leaves her. Rejected: sanity auras and monsters.
- **Don't Starve Together**, wiki page *Drowning*: a player who ends up in the sea without a boat drowns or washes up. Borrowed: the sea as what kills someone who cannot swim. Rejected: washing up on a shore (`docs/REFERENCE_DST.md` "Falling overboard": the crossing stays deadly).

## Risks

- She can be met on island 1 with nothing yet built; her thirst is the first pressure of the run. That is her design; a coconut a day is how she survived alone.
- A full party that all cling to the raft's tubes drowns her when the raft breaks. A float worn by anyone saves her; the libreta says she cannot swim.
- Every companion now goes with a capture's outcome; a test that counted on the old leave-behind would have to change (none did).
