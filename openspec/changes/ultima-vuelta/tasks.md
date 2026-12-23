## 1. Words and windows

- [x] 1.1 `RunHud.words_avoid_rects`, asked by the bubble through the prompt.
- [x] 1.2 A notice of two rows stands on the selected item's line while a window would cut it (`HudNotice.low_foot_y`).
- [x] 1.3 A language changed during a run says everything again, at sea and in a pause too (`RunHud.say_again`, `CrossingHud.say_again`, the pause menu's levels, the libreta's card, the quick-chat wheel), and the windows of people and things ask for it each time; the logbook shows up to seven runs.
- [x] 1.4 A picture that lost its window's last change of size is fitted again, in a pause too, and the window keeps its least size (`DisplayFit.is_misfit`, `GameShell`).
- [x] 1.5 In the lobby each name stands right under its figure, however many rows another one takes.

## 2. The world

- [x] 2.1 The first picture as dark as the clock (`NightDarkness`).
- [x] 2.2 The bench and the plain boards stand back (`DecorArtData.depth_at`, `StructureLook.depth`).
- [x] 2.3 Animals that have not turned look to both sides (`CreatureAnim.rests_left`).
- [x] 2.4 A roof over whoever rests in the shade (`RestPicture.By.ROOF`).
- [x] 2.5 The raft's plan in the sand and what is put in it, a party's too (`tools/art/rafts.py`, `RaftPieces.heaped`).
- [x] 2.6 No find lies in the raft's site (`IslandLayout._clear_the_bed`), and no salt (`IslandLayout.off_the_site`, `FoodSpots`).

## 3. Checks

- [x] 3.1 Tests with exactly 1 player, offline (`test_ultima_vuelta_solo`), and the painter's (`test_rafts`).
- [x] 3.2 Seen in the running game in both languages; import twice, smoke, the tests of all that reads the islands and the HUD, `openspec validate ultima-vuelta`.
