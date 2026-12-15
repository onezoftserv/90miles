# Tasks: la-leccion

## 1. Data and words

- [x] 1.1 `LeccionTuning` (game/scripts/npc/leccion_tuning.gd) and `game/resources/leccion_tuning.tres`: teacher, finds, gap and hold in hours, reach, the charts' id, the reward effects, the star catalogue (named stars with right ascension, pole distance and magnitude; Polaris at the pole), the shapes, the pointer and Cassiopeia stars, the guardians and the bright stars, latitude, degrees to pixels, faint stars (count, magnitudes, clearances), the view's offset range, the turn rates, the player's bubble lines (Spanish and English)
- [x] 1.2 `ItemUseData.UseAction.LOOK_UP`; `cartas_de_caridad.tres` (TOOL, the charts' capabilities, LOOK_UP with night and clear-weather conditions, spends nothing, spawn weight 0, no trade value) and its hand-drawn icon (tools/art/item_icons.json, fixes/items, both License.txt, the art tool test count)
- [x] 1.3 `hud_text.tres`: the use verb, the sky panel's rows and keys, the two refusal words, the skill effect's words
- [x] 1.4 Caridad's lesson lines in `caridad_talk.tres` (the generator): tonight, ask (two lines), again, wait, cloudy, found 1 with the charts, found 1 without, found 2, found 3, wrong guard, wrong bright, wrong

## 2. The skill

- [x] 2.1 `Practica.teach(skill, levels, own)` (host): own first, XP to the new level's within the cap, the level notice and the state told as news
- [x] 2.2 `EffectApplier` interprets ADD_SKILL_LEVEL (ACTOR, PARTY, ALL_PLAYERS; param `own`); `EffectLine` words it; both handled lists kept equal

## 3. The sky

- [x] 3.1 `PolarisSky` (pure): the stars from the catalogue and the run's faint field, the turn, the view offset from an opening's seed, the horizon, the visible stars with their places, star lookup by id, the shapes' segments, the guide
- [x] 3.2 `SkyView` (drawing) and `SkyPanel` (a `HudHoldPanel` in a centred window): rows, keys (the nearest star in a direction, interact points, pause closes), the slow turn while open, closing rules, the start highlight

## 4. The lesson

- [x] 4.1 `LeccionRole` under `NpcKeeper` (before the choices): host progress by body (finds, last find, hold), the first-meeting note in `talk`, the lesson lines in `reword` (ask, again, wait, clouds, tonight once), the sky offered to the talker's peer, the clear-sky test
- [x] 4.2 The pick: `send_pick` / `pick` RPC; the host's checks (can act, the sky last opened for them, tonight, a star of that sky, her reach for her sky); a find, the hold, her answers or the bubble, her charts at the run's first find in front of her (at her feet when full), the reward at the third
- [x] 4.3 The look-up: `ItemUser.use` runs a LOOK_UP use through the role on the host (clouds, too soon or held: a bubble; else a sky from the charts); `InventoryStrip.refusal_line` words a refused LOOK_UP use
- [x] 4.4 The talker's peer: `offer_sky` holds the sky, `talk_finished` opens the panel for her sky, the charts' sky opens at once; `say_line` shows the player's own bubble

## 5. Tests

- [x] 5.1 `test_la_leccion_sky.gd`: the catalogue (Polaris at the pole, the brighter stars, the faint stars' clearances), the turn (Polaris still, the rest 30° in two hours), the horizon hiding stars, the view offset, the guide from the Dipper or Cassiopeia, the panel's keys and closing
- [x] 5.2 `test_la_leccion.gd`: `Practica.teach` and the effect (levels, own, caps, the line, a client's copy), the effect line, her lesson lines in each case (night, day once, clouds, too soon, held, after three, the letter's choice first, the first meeting), finds and holds, her charts once and at her feet, the reward at the third, the picks the host refuses, the speech rules of every lesson line
- [x] 5.3 `test_la_leccion_solo.gd` (1 player, offline, a journey whose second island is the lighthouse key): her ask at night through the shell, the panel opened, Polaris picked, the charts, two finds more with "Mirar el cielo" two hours apart, Navegación +2 with its notice, the refusal by day
- [x] 5.4 `test_la_leccion_net.gd` (host + client): the client asked and answering, her answer on the client alone, the charts on the client, the host's player learning from the passed charts, refused picks, the level heard by both

## 6. Docs and checks

- [x] 6.1 docs/CHARACTERS.md (what was decided for *La lección*), TASKS.md
- [x] 6.2 Import twice, smoke, the headless game run, the art tool tests, the related unit tests, `test_run_bot`, then the full suite (5,747 of 5,749 pass; the two failures, `test_los_restos` and `test_inventory_hud_solo_run`, roll a random run seed and fail on main's code too)
