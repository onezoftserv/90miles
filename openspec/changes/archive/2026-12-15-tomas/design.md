# Design: tomas

## Shape

El Viejo Tomás rides on the companion framework (`papo` to `alfredo`). He adds:

- **Route knowledge**: `IslandRoutes.reveal_all` and the keeper's arrival step, with a call that names routes (`call_routes`).
- **A stay status**: `CompanionStatusData.stays_behind`, `CompanionData.stay_status_id` and `insist_morale`, the need STAY.
- **A new end state**: `EndingRoleData.NpcEndState.STAYED`, neither saved nor lost.
- **One ending slot in every ending**: `wave`.
- **A word with another companion**: `chat_<id>` lines, once each.

## Decisions

1. **Where he stands.** Decided: at the reef's empty raft (`balsa_vacia`, a POI every reef cay is guaranteed), islands 3 to 5, because CHARACTERS has him "on the shipwreck reef, sitting in the hull camp like it is his living room" and no shipwreck chain is built; the empty raft jammed on the rocks is the reef's wreck. Not island 6, because he must reach the last island with the party to ask to stay there.
2. **Chances with seven in the lot.** Decided: Tomás 0.2; Dayana and El Chino from 0.4 to 0.35; Marisol from 0.25 to 0.2; Yusnavy, Tania (0.25) and Alfredo (0.2) stay. Over seeds 1 to 400: 167 runs of one, 129 of two, 104 of three (the cap of three is reached in about a quarter of runs, not always); Dayana 136, El Chino 141, Yusnavy 123, Tania 102, Marisol 80, Alfredo 81, Tomás 74 (Dayana and El Chino together in 37; Dayana in 101 of seeds 1 to 300). Seed 0 (the fixtures' seed) now draws Tomás on 5, Alfredo on 5 and Yusnavy on 4. The bounds re-pinned in `alfredo` hold; dated comments added in `test_el_chino.gd`, `test_dayana.gd`, `test_tania.gd`, `test_yusnavy.gd`, `test_marisol.gd` (its chance assert now 0.2) and `test_alfredo.gd`.
3. **"Reveals all routes on arrival."** Decided: when he joins on an island and every time he lands with the party, the host marks every route the island offers as discovered (`IslandRoutes.reveal_all`, emitting `route_discovered` for each), because CHARACTERS says he has been to all of them. Discovery is the host's (routes start from the host), so no new sync is needed. A route still needs its carrier, its clock and its requirements: knowing the way is not having the boat.
4. **Saying it.** Decided: he calls the newly revealed routes out by name over his head, every peer formatting the names in its own locale (new RPC `call_routes`: the line's `%s` filled from route ids, at most 16). Nothing is said when nothing was hidden. His lines start with a year ("En el noventa y cuatro pasé por aquí...").
5. **Half a walk, thirst x1.3.** Decided: `walk_speed_mult` 0.5 (his run is half as well; CHARACTERS gives no running rule), `thirst_drain_mult` 1.3. Both were data fields already.
6. **Raft and board refused.** Decided: `allowed_vessels` BOAT, TURTLE, DOLPHIN_POD and CAR (CHARACTERS adds the almendrón, which is not built), so the raft, the tarp sail and the Gulf Stream raft (all RAFT) and the binoculars swim (SWIMMERS) are refused through Marisol's rule (`refuses`, `refuse_vessel`); no board route exists, and BOARD is off his list. The dolphins carry their riders swimming and he can swim: CHARACTERS names the dolphins among his ways.
7. **A raft that leaves without him.** Decided: he is left behind (LEFT_BEHIND, `companion_tomas_left_behind`) and *Los que llegamos* puts his cap on the empty chair, because the party chose a vessel he had refused; that is not the wish to stay that earns the wave. Both refusal lines start "Ni muerto." because his calls take turns across his states.
8. **The final approach.** Decided: "the final approach" is reaching the journey's last island (`IslandTravel.on_last_island`), the cay before the final crossing. There he takes his `quedarse` status once a run (walk 0: he sits down; boards nothing), calls `ask_stay`, and his badge says "Se quiere quedar" (new need STAY, ranked first after FLED, because it decides whether he comes at all). His ask says the old rule ended in 2017 (pies secos), standing in for *El pilote*.
9. **Insist.** Decided: a talk while he asks insists: the status goes, every living player loses 20 morale (`insist_morale`, through the meters' MORALE as Marisol's loss), he answers (`insisted`) and boards the next vessel he accepts. One talk is enough: CHARACTERS gives one choice, not a negotiation.
10. **Let him stay.** Decided: a route that takes the last living players off the island while he asks lets him stay: new end state STAYED (appended to `NpcEndState`), flag `companion_tomas_stayed`, no morale cost, and his `stay_wave` call. RunSummary counts STAYED neither saved nor lost, so *Todos* stays possible, and `EndingScene.fills` gives LOST roles nothing for him.
11. **He waves in every ending.** Decided: a `wave` slot right after the title of *Todos*, *Los que llegamos*, *Solo* and *Devuelto* (his role has no ending list), because the wave is the first thing seen looking back. *El Niño* has no scene yet.
12. **Arrived.** Decided: his line ashore ("A la tercera va la vencida") fills *Todos*' `beach` and *Los que llegamos*' `pier` (one dialogue state, two roles), because both are where the party touches land.
13. **Lost.** Decided: died or left behind, his cap with "1994, 2005" and a date he never wrote, on the empty chair.
14. **Swears like a sailor, apologises to Marisol's belly.** Decided: every swear has a soft variant; with Marisol alive on the island the first talk plays `chat_marisol` once (new generic `chat_<other id>`: a companion's first talk while that companion travels with it), then his stories. The swearing is Cuban (coño, carajo, cojones, cabrón).
15. **El pilote.** Decided: not built (only in `docs/CHARACTERS.md` and the content manifest), so no lines for it; recorded as follow-up 6.1.
16. **Flags.** Decided: `companion_tomas_alive`, `companion_tomas_left_behind`, `companion_tomas_stayed`.
17. **Art.** Decided: composed from the tracked MetroCity people parts (`body_man`, skin row 1, `outfit_tee_shorts`, `hair_cap`, the fisherman's cap) with a faded navy ramp from DB32 (#5b6ee1, #306082, #3f3f74, #222034). No new pixels.
18. **Voice and satire.** Decided: dry, slow, every story starts with a year (1962's rifle against an enemy who never came, 1980's Mariel, 1994's raft highway, 2005's hook). Satire hits the system and the history; no real person is quoted.
19. **Run bot.** Decided: no bot rule. He stands at the reef's wreck and joins only on a talk the bot never makes.

## Reference games

`reference/` is cloned. Ideas and structure only; nothing copied.

- **Shattered Pixel Dungeon**, `items/scrolls/ScrollOfMagicMapping.java`: reading it reveals the level's layout. Borrowed: knowledge of the level handed over at once. Rejected: a consumable (his knowledge comes with him to every island).
- **Brogue CE**, `src/brogue/Items.c`, `magicMapCell`: cells become known without being seen. Borrowed: marking without walking there. Rejected: revealing secrets and items; he reveals only the ways off.
- **DCSS**, `crawl-ref/source/map-knowledge.cc`, `magic_mapping`: map knowledge within a radius, with a message. Borrowed: the message that says what was learned (his named routes). Rejected: the radius and the proportion.
- **Shattered Pixel Dungeon**, `actors/buffs/Slow.java`: a creature acting at half speed. Borrowed: a plain half-speed factor. Rejected: a timed buff (his is permanent).
- **DCSS**, `crawl-ref/source/god-companions.cc`, `add_companion`: allies kept in a list that survives level changes, and lost when left. Borrowed: a companion record that outlives the island and settles as staying or lost. Rejected: recalling one left behind.
- **Shattered Pixel Dungeon**, `actors/mobs/npcs/Ghost.java`: an NPC whose story ends in a choice. Borrowed: a companion's ending decided by the player. Rejected: a reward for the choice (each has its own cost).
- **Don't Starve Together**, wiki page *Map/DST* and *Map Scroll*: a map revealed by an item or shared by another. Borrowed: revealed knowledge for the whole party. Rejected: map sharing between players by item.
- **Don't Starve Together**, wiki page *Pig/DST*: a follower that leaves when its terms end. Borrowed: a follower that may part from the party on its own terms. Rejected: loyalty bought with food.

## Risks

- A party that always takes the raft cannot keep him; that is his need. The launch prompt names him first.
- The reveal names up to seven routes on a reef cay; the call is a single line over his head and can run long.
- STAYED counts as neither saved nor lost: a solo run with only him met and staying gets *Solo*, not *Todos* (survivors 1).
