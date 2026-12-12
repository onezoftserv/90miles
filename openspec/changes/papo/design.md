# Design: papo

## Shape

One companion, small and honest, built on what exists:

- **Talk system** (`first-voices`): `NpcKeeper`, `NpcTalk`, its roles and its talk panel.
- **Entity spawner**: the session's, used for creatures and sites.
- **Wreck route** (`wreck-repair`).
- **Build and mend timers**: `Crafter.recipe_time` and the RouteSighting hold.
- **Ánimo auras**.
- **Companion badge contract**: `CompanionState` and `CompanionNeed`.
- **Ending scene**: `el-estrecho`'s `EndingScene`.

The new pieces:

- `CompanionKeeper` (an `NpcRole`): host state and RPCs.
- `CompanionBody`: a synced puppet the host moves.
- Three pure helpers: `CompanionVitals` (meters), `CompanionFollow` (walk) and `CompanionSkill` (work factors read from the bodies).

## Decisions

1. **Where he stands.** Decided: beside the launch on a reef that offers `wreck_repair`, island 3 or later, because the character is "found alone on a wreck island, repairing the boat you need", and the reef chain already rolls the wreck (1 row of 8, 2–3 rolled). It cost one new field, `NpcSpawnRuleData.route_id`. With it, `NpcPlacement.rule_for` takes the offered routes and `NpcKeeper._place_all` anchors on the route's sighting cell. No new POI or generator change was needed, and the island seeds are untouched.
2. **No spawn chance.** Decided: he always stands where the wreck rolls (no 0.5 roll), because the wreck's own roll is already the chance, and `NpcPlacement` rolls no chances in v1. `max_per_run` 1 keeps him to one island.
3. **Joining.** Decided: the first talk joins him (greet + join lines), with no favour first, because the brief says "talk and he joins" and Brogue frees a captive with one act. The join is deferred one frame, since the standing figure being talked to is the node that goes.
4. **Body.** Decided: a separate `CompanionBody` spawned through the session's `EntitySpawner` (`spawn_companion`, kind `companion`), with its own `MultiplayerSynchronizer` (position, health, thirst, flask, alive, facing at 0.1 s), because:
   - the spawner gives every peer, a joiner too, the node at the same path, and frees it with the island;
   - a synchronizer on a locally created node could reach a client before the node exists.

   The standing figure stays an `NpcBody`, so the talk system is reused unchanged.
5. **Host state.** Decided: the host keeps each companion's record in the keeper (`Member`), and the body only shows it. The record lives across islands and crossings, while bodies are per island. Clients get `where`, `fate` and `riders` by RPC (`receive_member`) and read the meters from the body.
6. **Meters.** Decided: a simplified health + thirst + flask model (`CompanionVitals`), not `SurvivalMeters`, because the npcs-dialogue spec asks for "simplified: thirst, health" and `SurvivalMeters` is player-shaped (hunger, energy, morale, statuses, downed). The numbers:
   - thirst at the players' base rate ×1.5 (no sun or night factors: a simplified meter);
   - a 20-unit swig at thirst 60 from a 100-unit flask (about 11 minutes);
   - health −0.5/s at 0 thirst and +0.05/s otherwise.

   From a dry flask to death takes about 10 minutes, long enough to notice the badge.
7. **What hurts him.** Decided: only thirst in v1, because making creatures, patrols and captures target a non-player would touch every brain. The badge, the dry-flask aura and death by thirst make the need real.
8. **Following.** Decided: the host walks him on the island's `CreatureNav.land` grid (AStarGrid2D: beach, dune, mangrove and shallows open, deep water solid):
   - he heads for the nearest living player on the island, stops within 2 tiles, and runs (`MovementModel.RUN_SPEED`) past 5 tiles, else walks;
   - he waits at the nearest land cell for a swimmer;
   - the plan is refreshed at most every 0.5 s.

   The grid is `land`, not `dry`, because players wade the shallows and a dry-only follower was stranded on the sandbar's islets.
9. **Never blocks.** Decided: he has no collision and his talk point has priority −1, so anything else in reach (a site, a raft, a pick-up) wins the interact button while he stands beside the player.
10. **The need: the flask.** Decided: a number on Papo (flask units) and not an inventory item, because companions have no inventory and the badge already reads a state. A player holding a cup of rain, still or well water, a coconut, suero or rum and holding interact on him pours one unit in. The units per item are data in his block (`flask_fills`), and rum fills him up, with its own line.

    Decided: through his talk point, not G/Y. The give button's receiver, room and weight checks are about players, and the prompt names the act ("Llenarle el pomo a Papo"), which a solo player sees. G/Y only shows a teammate's name.
11. **Morale.** Decided: his body carries an Ánimo aura through the existing `animo_auras` group:
    - with a drink in the flask, `company` (a lone balsero is not alone at night beside him);
    - with the flask dry, the new `pomo_vacio`: −0.1/s within 6 tiles, no company. That is "morale crashes" at the same rate as fear (`miedo`) and the broken raft.
12. **Skill.** Decided: BUILD_SPEED ×2 and REPAIR_SPEED ×2 as `ModifierData` in his block, working on a worker within 4 tiles (`skill_range_tiles`), and only on rafts (`VESSEL`, `VESSEL_UPGRADE`, `VESSEL_REPAIR`). Reasons:
    - the brief says "a raft being built or mended";
    - a bus mechanic is a vehicle man;
    - a bench craft is not a build.

    Several companions near do not stack (the best factor wins). The wreck's bailing hold halves beside him, through a new `RouteData.care_is_repair`, because the wreck is literally the boat he was mending. The turtle's net is not a repair.
13. **Load order.** Decided: `CompanionSkill` reads bodies by group and fields, and `IslandRoutes` and `CompanionBody` find the keeper by the `companion_keepers` group. A typed reference from `Crafter` or `RouteSighting` to the keeper pulled `IslandTravel`'s preloaded island scene into the structure scenes' load and broke the import ("Busy").
14. **Crossing.** Decided: he boards when a route starts if he stands within its `board_radius_tiles` of the anchor and the vessel has room after the players. Players come first: a seat is never taken from a player.
    - FIXED: riders + his seats ≤ capacity. The turtle takes one player and Papo, not two players and Papo.
    - Swimmers: only if he can swim. He can.
    - Others: always.
    - His block's `allowed_vessels` is honoured.

    At sea he has no body and his meters wait, because the crossing owns its riders and drawing him aboard is art for later. He lands beside the first living rider of his route (`NpcPlacement.cell_for`). If none of his route's riders lives by then, he was lost at sea (DIED).
15. **Left behind.** Decided: when a route takes the last living players off his island without him, he is left behind at once (`companion_papo_left_behind`). This is the npcs-dialogue scenario. An island change or the landing with him still ashore does the same. While a teammate stays on the island, he stays with them.
16. **Fates.** Decided: `CompanionKeeper.fates()` is computed on every peer from the synced record plus `IslandTravel.landed`:
    - ARRIVED: aboard the last crossing with a living rider.
    - DIED: dead, or no rider alive.
    - LEFT_BEHIND.
    - ANY: still with a party that never landed. The summary counts this as lost, since nobody saved him.

    So a client's summary needs no late message.
17. **Ending order.** Decided: `EndingScene.pick(landed, devuelto, survivors, met, lost)`: Devuelto, Solo (one survivor), Todos (at least one met and none lost), Los que llegamos. Survivors are the living players plus the companions who arrived. A lone balsero who loses Papo gets *Solo*, as the design's order says. The empty chair shows in *Los que llegamos*, so a party of two or more who lose him.
18. **Ending slots.** Decided: a slot line (`DialogueLineData.slot`, already in the data model) is not a page of its own. It becomes the lines of each companion whose `EndingRoleData` fills that slot in that ending for its fate. Role `LOST` means any loss (died or left behind). The ending files are never edited for a new companion.
    - `ending_todos.tres` (new, handwritten) has a `beach` slot: Papo last off the boat, patting it like his Chevy.
    - `ending_los_que_llegamos.tres` gains `empty_chair` after "Sobra una silla": his dented flask on the chair.
19. **Flags.** Decided: `companion_papo_alive` is set on joining and cleared on loss; `companion_papo_left_behind` is set when he is left behind. Both are declared in `ending_flags`.
20. **Art.** Decided: a look composed from the tracked MetroCity people parts (`body_man`, skin row 2, `outfit_tee_shorts`, `hair_4`), with a mechanic-blue clothing ramp from the master palette (cornflower, venice blue, deep koamaru, valhalla), as Ramón and the other NPCs are drawn (`NpcLookData`). No new pixels and no `tools/art` run. Dead, the figure lies on its side, greyed (drawing only).
21. **Voice.** Decided: handwritten Spanish first with English:
    - his greeting (the buses, the three rafts) and the join deal ("yo arreglo y tú cargas");
    - four chat lines in a cycle: the Chevy with Lada parts; "cosa de na', dame diez minutos"; an invented bus-stop sign, «El transporte es tarea de todos», whose satire is of the system and quotes no real person; the nut;
    - flask lines (filled, rum, full, dry) and two libreta lines.

    Characters use the contractions; the narrator stays plainer.
22. **Badge.** Decided: `CompanionState` gains `flask` (0–1, −1 for none; an older answer without it has none), and `CompanionNeed` gains FLASK ("El pomo vacío"), after HURT so that thirst and wounds come first.
23. **Run bot.** Decided: the bot needs no Papo rule. He never blocks a path or an interact target, and he boards whatever the bot starts.

## Reference games

`reference/` is cloned. Ideas and structure only; nothing copied.

- **Brogue CE**, `src/brogue/Movement.c`, `freeCaptive` / `becomeAllyWith`: one act turns a captive into a follower whose leader is the player. Borrowed: one talk and Papo joins. Rejected: the shackled-captive framing and its "free them" hold.
- **Brogue CE**, `src/brogue/Monsters.c`, `moveAlly`: an ally within a few cells of the player mills about, and further away it paths toward its leader. Borrowed: stand within 2 tiles, path when farther. Rejected: the scent map, blinking to the leader, and allies fleeing or fighting (Papo does neither in v1).
- **Brogue CE**, `src/brogue/RogueMain.c`, `startLevel`: allies near the stairs follow the player to the next level, arriving after a delay set by their distance. Borrowed: who stands near the vessel when the route starts crosses with the party. Rejected: the delayed arrival (Papo lands with his route's riders).
- **Shattered Pixel Dungeon**, `actors/mobs/Mob.java`, `holdAllies` / `restoreAllies`: allies within 5 cells of the hero are held between levels and restored on free cells next to the hero's arrival. Borrowed: the record survives without a body during the crossing, and he lands on a free cell beside a rider. Rejected: directable allies.
- **DCSS**, `crawl-ref/source/mon-transit.cc`, `_mons_can_follow_player_from`: only friendly, able-bodied followers next to the player follow down the stairs. Borrowed: only a living companion within the boarding radius boards. Rejected: the speed and enchantment gates.
- **Don't Starve Together**, wiki pages *Pig* and *Chester*: a befriended follower keeps near its leader and comes along; Chester carries things. Borrowed: a follower that keeps near the nearest player. Rejected: loyalty timers bought with food (Papo's need is the flask, not a timer), and carrying the party's items. Our notes in `docs/REFERENCE_DST.md` (creatures section) already flagged "feeding builds trust, neglect erodes it" as the idea to revisit for companions. The flask is our version: neglect it and Ánimo sinks, then he dies.

## Risks

- A route launched from far from Papo leaves him behind. That is the design, and the badge and the boarding radius (6 tiles for the wreck) make it visible. A future HUD line could warn.
- He has no body during a crossing, so the badge disappears at sea and comes back on landing.
- A party captured and released at the next island leaves him behind, since he was never aboard.
