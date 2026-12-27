## Why

`a-dos-pantallas`, `al-caido-lo-suyo`, `a-bordo-con-nombre`, `la-gente-distingue` (#722) and `que-se-vea-de-lejos` (#726) went in on 2026-12-27. Read a second time against the game, twelve small promises of theirs did not hold to the end:

- `al-caido-lo-suyo` says that what asks nothing of its reader is said whole to whoever is down. The page a crossing opens with was kept from them also when it orders nothing: that the plane called the American cutter in, or that the guard's cutter sees nothing in this fog. The other way round, the jellyfish still told them to turn, the sixth way of the far squall told them, and everybody, to tie everything down, and the guard's page in fog ended in an order.
- `a-bordo-con-nombre` cheers as "back aboard, dripping" whoever was in the water while nobody held the course. A fall from long before, while a friend held it, counted too.
- `la-gente-distingue` has Yoyo say that today's tow has left once somebody left with it. The notice of his going, at dusk, still told whoever stayed that he waits for them out at sea with the tow. It also named him to a player who had never talked to him.
- `que-se-vea-de-lejos` says that with "Grande" every window keeps its corner, with its words whole and none over another. Beside a weather of two rows, a goal that names three friends was pushed over the meters, and past the left edge of the view when two of them had lost their connection. The red flag of a danger lay over the word beside Calor. Alone on the buoy, the tide's hint took three rows and the sign of the mast covered its count. A weather whose words changed from one row to two kept a window a row or two too tall. A friend's name of fifteen or sixteen letters lost its last ones.
- `el-cristal-explicado` puts no line of its picture over a button. For whoever plays with "Modo zurdo", the line of "Golpear" turned on the wrong side of its button and crossed the one that gives.

## What Changes

- Whoever is down reads the cutter's opening page when it says no more than what is so, and the jellyfish's call without its order. The guard's page in fog and the far squall's sixth way order nothing to anybody.
- A fall while the course is held is not one to be cheered back from.
- "Yoyo salió con el motor tosiendo. El motor se despidió por los dos." for whoever stays once his tow has gone; and "un lanchero" for whoever has not talked to him since they joined.
- With "Grande", beside a goal that has no room before it, the weather is read in one row of small letters. Beside the friends' window the weather's rows are as wide as before; with nobody there they may be wider, and no hint takes three.
- With either size of letters, a goal that would reach the meters or the friends is read in two rows, and what stands under it stands a row lower, a note that was already up too.
- The word beside a meter waits under a danger's flag too.
- A friend's name, and what is said of them, that has no room in large letters is read whole in the small ones.
- The picture of a phone's glass turns its lines with the buttons.

Words and drawing only. No balance number changes and nothing new is sent between peers. With exactly one player, offline: the cutter's page, the jellyfish, the squall, the boatman who goes without having been met, the flag, the tide's hint and the left hand's picture; the rest needs a friend.

## Capabilities

### New Capabilities

### Modified Capabilities
- `crossing`: "A danger called to whoever is down".
- `npcs-dialogue`: new, "The boatman's going is told as it is".
- `ui-shell`: "HUD layout" (from the text of `seguir-sin`), "Objective row", "Large letters reach the run's windows".

`phone-play` "The glass explained" and `crossing` "Overshoot warning line" already say what the game does now.

## Impact

- `game/scripts/crossing/crossing_cutter.gd`, `crossing_calls.gd` (`cutter_warning_asks`), `crossing_drift.gd`; `game/scenes/crossing/crossing_hud.gd` (`flag_rect`, the jellyfish); `game/resources/crossing_text.tres`, `cutter_tuning.tres`.
- `game/scripts/npc/boatman_keeper.gd`, `game/resources/dialogue/yoyo_talk.tres` (`left_spent_notice`).
- `game/scenes/ui/objective_row.gd`, `note_label.gd`, `run_hud.gd`, `teammate_block.gd`; `game/scenes/phone/glass_picture.gd`.
- Comments only, where `los-menus-en-grande`, `la-musica-cuando-toca` and `lo-que-hay-aqui` left an older word: `comfort_screen.gd`, `summary_screen.gd` (one constant's name), `libreta_page.gd`, `audio_manager.gd`, `interact_prompt.gd`; and a line of the log of `measure_android.py`.
- `test_segunda_lectura_solo.gd`; `test_que_se_vea_de_lejos.gd` for the windows and `test_el_cristal_explicado.gd` for the left hand.
