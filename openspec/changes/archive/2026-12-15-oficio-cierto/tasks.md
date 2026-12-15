# Tasks: oficio-cierto

## 1. Kits

- [x] 1.1 Each background file names its kit in `starting_items` (El Recomendado none).
- [x] 1.2 `Oficio.set_background` hands the kit once (`kit`, `_hand_kit`); a second choice, a rejoin or a resumed client hands nothing.
- [x] 1.3 The oficio window shows "Lleva: …" (`OficioScreen.kit_line`).

## 2. True lines

- [x] 2.1 Skill lines for the Pescador, Médico and Maestro say what the game does; the Músico's description says he brings the maracas.
- [x] 2.2 `SpotMeter.stealth_level_of` reads the background's Stealth (the own start level).
- [x] 2.3 `Pelea.noise_factor`: the Ex-militar's swings and blows carry half as far (`NOISE_RADIUS` 0.5).
- [x] 2.4 `BackgroundData.drain_away_from_water_tiles`; the Pescador's manía pays only with no water within 3 tiles.

## 3. Herencia

- [x] 3.1 `Herencia.carries`: `keep` and `apply` skip a background's own recipe.

## 4. Picked at the start

- [x] 4.1 "Jugar solo" opens the oficio window first; a pick starts the run, "Volver" stays.
- [x] 4.2 The lobby's "Tu oficio" row opens the window for host and clients.

## 5. Docs and tests

- [x] 5.1 `docs/GAME_DESIGN.md` §10: kits and skills as built.
- [x] 5.2 `test_oficio_cierto.gd`, `test_oficio_cierto_solo.gd` (1 player), `test_oficio_cierto_net.gd`.
- [x] 5.3 Re-pin `test_title_screen.gd`, `test_recetas_de_oficio_solo.gd`, `test_la_herencia.gd`, `test_la_herencia_net.gd`, `test_capture_data.gd` (the Maestro's and Médico's kits) and `test_use_on_crossing.gd` (selects the rain cup's slot, the kit takes the first); `PeopleRig.shell` takes the kit back, because the people tests count what the player holds. `test_item_sources.gd` (todo-aparece) counts each background's kit as a source at the run's start.
- [x] 5.4 The full suite and the four-player co-op check pass.
