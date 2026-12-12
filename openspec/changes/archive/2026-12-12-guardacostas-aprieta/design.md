# Design: guardacostas-aprieta

## The numbers

| `patrol_boat.tres` | before | after | what it does |
| --- | --- | --- | --- |
| `soldier_chase_tiles_s` | 5 | 6.5 | a run is 6: the lead shrank by nothing and grew by 1 tile/s; it shrinks by 0.5 tiles/s now |
| `capture_touch_s` | 2 | 1 | seconds of unbroken touch within `capture_touch_tiles` (1) |
| `soldier_day_sight_tiles` | 6 | 8 | cone length by day (120° wide, unchanged) |
| `soldier_night_sight_tiles` | 5 | 6 | flashlight length at night (60° wide, unchanged) |
| `point_search_tiles` | 2 | 3 | how far from a searched point a hidden player is found |

Unchanged: the 2 s spot time and its 0.5/s drain, the soldier's 3 tiles/s walk, the 3 s point search, the 180 s search, the boat's own lock and chase.

## Decisions

- **D1. The rule.** A soldier that sees you is faster than you on open ground. You escape by not being seen, by breaking its sight (cover, a decoy, the water, distance gained before it spots you) or by moving away from where it lost you before it searches there. Decided by the lead after the owner's played run; not reopened here.
- **D2. What running still buys.** Time. From a lead of L tiles the soldier needs (L - 1) / 0.5 s to reach the touch and 1 s more to capture: 5 s from 3 tiles (30 tiles of running), 15 s from the 8 tiles of its day sight. That is time to reach cover or the water, not a way out by itself.
- **D3. The spot time is the head start.** The meter still needs 2 s in the cone. A walking soldier moves at 3 tiles/s, so a player who runs the moment the cone touches them leaves an 8-tile cone in under 2 s from any distance over 2 tiles. Seeing the soldier first is worth more than before; being caught unaware in the open is worse.
- **D4. The chase runs straight over open ground (code).** Found by the tests, not planned. `CreatureBrain.follow_path` walks cell centre to cell centre and drops what is left of a tick's movement at each centre, and it replans at most every 0.5 s. Measured on a 28-tile beach with a soldier at 6.5 tiles/s behind a runner at 6: at 30 ticks a second the 3-tile lead grew to 6 in the first half second (the soldier stood waiting for its path) and then held at 6.0; at 10 ticks a second it held at 5.7. The soldier's real speed was a run's, never more, so "faster than you" was false whatever the data said. No value of `soldier_chase_tiles_s` fixes it cleanly: the real speed moves in steps (60 / n tiles/s at 60 ticks) and differs between 30 and 60 ticks. The smallest fix in the soldier's own file: in CHASE, while every point of the straight line to the target (checked each half tile) is ground it can stand on, it steps straight toward the target at its chase speed and stops half a touch short; otherwise it follows a path as before. `follow_path` itself is shared by every creature and is not touched.
- **D5. Around an obstacle the old path walk remains.** A player who puts water, or anything the soldier must walk around, between them gains on it. That fits the rule (it is "breaking the line"), and it is why the straight run is limited to open ground.
- **D6. The search reaches 3 tiles.** Hiding where you were lost and staying there is found, as before; the safe distance moves from past 2 tiles to past 3.
- **D7. Hiding still breaks a chase by sight at once**, at any distance, even inside the touch. guardacostas-capture §5 rejected the "seen once, cover no longer hides you" rule and this change keeps that: with a faster soldier it is the main way out.

## Measured (2026-12-11)

- Squad search, 100 seeded runs an island (`test_squad_search_coverage.gd`): a player standing still in the open is spotted in 82% of searches on the sandbar and 85% on the coast cay (50% and 52% with the 6-tile sight).
- Steps from any land cell to cover that is out of a point search's reach: at most 8 on the sandbar and 16 on the coast cay (13 before, with the 2-tile reach). 16 steps is under 3 s at a run.
- Solo on the real sandbar (`test_capture_solo.gd`): spotted 3 tiles ahead of a soldier on a 37-tile open stretch, a runner's lead is 2 tiles after 2 s and they are captured at about 5.2 s.

## Fairness: what worries

- **Scrub patches are too small to slip through.** On the sandbar no scrub patch is more than 6 cells and none runs 3.5 tiles; on the coast cay the patches are 4 or 5 cells. With the 2-tile reach a crouching player could crawl out of a search inside one patch; with 3 tiles nobody can. Only one patch of other cover on each island (roofed or mangrove cells: 12 cells on the sandbar, 15 on the coast cay) is deep enough. So "move on" now means getting up and crossing open ground to other cover in under the 2 s spot time, while the soldier walks to where it lost you (the solo tests do exactly this). It works, but it is a harder read for a new player than "crawl away". If it plays badly, the cheapest levers, in data: `point_search_tiles` back to 2.5, or `point_search_s` 3 to 4.
- **Found with no way out.** A player found by a point search is exposed while within 3 tiles of where they were found, and the soldier is now faster: once found, capture is certain unless they reach the water or a teammate frees them. That was nearly true before (exposure is not new) but a run used to break it.
- **A lone player with no energy to run** is caught from any distance once spotted in the open. Not new in kind, more common now.
- **Deep water.** A soldier never enters deep water and its chase holds while the swimmer is within its sight length, so it stands at the shore. Not changed here and not tested here; worth a played look.

## Reference games

`reference/` is not cloned in this cloud checkout, so no file or function is named for Shattered Pixel Dungeon, Brogue CE or DCSS. From what those games are known for, as ideas only: a pursuer as fast as you or faster is escaped by breaking its line of sight and being elsewhere when it arrives at the last place it saw you, not by distance. Borrowed: exactly that, and that the pursuer goes to the last known position and gives up there. Rejected: a pursuer that tracks by scent or sound after sight breaks (our soldier only searches the place).

Don't Starve Together (wiki pages "Hound", "Bush Hat", "Walking Cane"): its pack hunters are faster than an unaided player, so the answer to them is preparation and terrain, not running; a speed item buys distance. Borrowed, as an idea: the chaser that outpaces you makes the stealth before the chase the real game. Rejected: a fight as the answer (our soldiers are never fought), and hiding in plain sight while watched (guardacostas-capture already rejected the Bush Hat reading; hiding here must be real cover).

## What is left

- The main spec `guardacostas-stealth` "Soldier sight" (6 tiles, 5 tiles, 5 tiles/s, scenario "Outrunning a soldier") is stale until this change is archived with a MODIFIED delta there.
- Host and client by hand; a played run by the owner.
- Run bot, seeds 1 to 20, measured with la-practica in the same tree: careful solo 16 of 20 wins (17 before), careful four 17 (18), rusher 4 (3), novice solo 0, novice four 2; captures over the 20 runs 1, 20, 0, 0, 10. The bot hides by rule, so it barely feels the change. The scripted sandbar HUD run (`test_inventory_hud_solo_run.gd`), which never hides, was caught in about 1 run in 3 after its fire's smoke brought a squad; that test now lands no squad, since its subject is the HUD and the chase has its own tests.
