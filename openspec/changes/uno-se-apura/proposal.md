# uno-se-apura

## Why

Three friends were played in three real windows, letting one of them do the careless thing each time (2026-12-23).
Most of it was already fair: a friend who drinks everything reads that another needs it more, and the sea brings
wood again after each squall. Five things were not:

- One second of holding a button took the raft away while a friend was still ashore. Nobody was told before, and
  the one left behind read afterwards that "the raft left", not who had taken it.
- A friend rowed away by the guard, or one who quit the game, took the raft's inner tubes with them. On an island
  whose tubes never come back that left the other two with no raft.
- A friend who leaves by another way (a rigged board) did the same.
- With a friend tied up in the guard's dinghy, the others' goal still said to look for tubes, and the captive's own
  did too. Nothing said that they can be set free.
- A friend who walked away from the keyboard looked exactly like one who was playing.

## What Changes

- The launch prompt names the friends who would stay, before the companions.
- The first press of a launch that leaves a friend ashore is only a warning, spends nothing and hails nobody. Whoever
  pressed reads who stays, and each of those friends reads who is about to go. A second press within 6 s goes.
- Whoever is left reads who took the raft.
- Raft materials that leave the island in one friend's bag come back with the tide, as far as the others fall short.
- Two goals: whom to set free, and for a captive who can do it.
- "En la luna" beside a friend who has done nothing at all for 90 s.

No difficulty number changes. With exactly 1 player nothing changes.

## Impact

- Specs: escape-routes, inventory-hud, island-generation, ui-shell
- Code: `island_routes.gd`, `route_refusal.gd`, `route_stay.gd`, `route_words.gd`, `interact_prompt.gd`,
  `sandbar_island.gd`, `capture_scene.gd`, `coop_session.gd`, `objective.gd`, `idle_watch.gd`, `run_hud.gd`,
  `teammate_block.gd`, `hud_text.tres`
