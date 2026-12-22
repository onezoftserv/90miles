# Tasks

## 1. Content

- [x] 1.1 Reshape the sandbar's bay dune edge in `sandbar.tres` (design D1 to D4): only `:` and `.` swap.

## 2. Tests

- [x] 2.1 `test_dunas_largas.gd`: no square jog on bare dune past the one D4 keeps, the west run and the two western diagonals, land, palms and bay tips unchanged, and a 1-player offline test (the solo sandbar's view draws at least 110 dune slope pieces).
- [x] 2.2 Re-pin `test_terrain_art.gd`: the sandbar's dune 1,143 to 1,112 (1,146 to 1,115 with its palms) and the palm at (23, 31)'s dune mask 7 to 15, each with its reason.
- [x] 2.3 The tests that pinned the island's old dice (design D6): the net in `test_sandbar_island.gd` and `test_sandbar_net.gd`, Matas' own plants in `test_fruta_roja_solo.gd`, no food on the ground in `test_interact_prompt.gd`'s perched-gull test.
- [x] 2.4 Import twice, smoke, and the full GUT suite; CI runs it again.
