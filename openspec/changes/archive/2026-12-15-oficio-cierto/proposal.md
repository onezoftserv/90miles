# Proposal: oficio-cierto

## Why

The 2026-12-12 harsh review (Incoherent 4, Unfun 5) found that the oficio screen promises what the game does not do, and that the oficio is picked where nobody looks. Checked against the code before this change:

- **No kit.** `BackgroundData.starting_items` is read by nothing, so no background starts with anything, although `docs/GAME_DESIGN.md` §10 gives each one a kit.
- **Skill lines that promise nothing.** The Pescador "lee la marea", but every player sees the tide mark. The Médico "reconoce las plantas", but no plant is unknown to anyone (`identified_on_sight_by` is read by nothing). The Maestro "ve islas, encuentra textos", but neither exists. The Mecánico's line is true: a background with the Building skill works every raft recipe at 2× (`Crafter._skill_factor`), so the review's "1.07 times" claim was wrong.
- **The Ex-militar.** "Hace menos ruido": his Stealth seam returns 0 (`SpotMeter.stealth_level_of`), and his fights are as loud as anyone's.
- **The Pescador's manía** says "lejos del agua se le va el ánimo" but pays wherever he stands on the island, swimming included.
- **Herencia** keeps every recipe a run taught for good. That includes another background's own (Ramón teaches the Pescador's salting to anyone, the page teaches the Mecánico's caulking), so after one run the recipe a background is known by belongs to everyone.
- **Picked in Ajustes.** The only decision before the first crossing is buried in a settings window. Shattered Pixel Dungeon asks for the class before the first floor.

## What Changes

- **Kits.** Each background's `starting_items` is handed by the host once, as the run sets the background: Pescador the fishing line; Mecánico pliers and 4 nails (the nails of one clavazón); Médico 2 aloe and 2 rags; Maestro the nautical charts; Músico the coconut maracas his songs need; Ex-militar the machete; El Recomendado nothing. A second choice, a rejoin or a resumed client hands nothing. The oficio window shows the kit ("Lleva: …").
- **True skill lines.** Pescador "pesca más rápido y le va mejor con la nasa"; Médico and Maestro add what they already do, talk the guards round after a capture when in good spirits (the capture plea); the Maestro holds the course at sea (the crossing drift's navigator). The Mecánico, Músico and Ex-militar lines stay. The Músico's description now says he brings the maracas.
- **The Ex-militar.** His Stealth stands at the practice start level for an own skill (1: a patrol needs 3 s to spot him, not 2), and his swings and blows carry half as far (`NOISE_RADIUS` 0.5 in his background file).
- **The Pescador's manía** pays only with no water within 3 tiles (`drain_away_from_water_tiles`), looked at again every 0.5 s so the tide counts.
- **Herencia** carries only taught recipes that name no background; a background's own recipe taught in a run lasts that run. A profile kept before still lists them, and the host passes them over.
- **Picked at the start.** "Jugar solo" opens the oficio window first ("¿Qué oficio llevas?", the saved one focused); a pick saves it and starts the run, "Volver" leaves the title as it was. The lobby has a "Tu oficio: <name>" row that opens the same window for each player, host and clients. Ajustes keeps its row.
- `docs/GAME_DESIGN.md` §10 lists the kits and skills as built.

## Solo

Every rule works with exactly one player, offline: the kit is handed by the offline host, "Jugar solo" asks the oficio, the manía, the Stealth level and the quieter fights are read on the one player, and Herencia keeps what one player learned. `test_oficio_cierto.gd` and `test_oficio_cierto_solo.gd` are 1-player tests; `test_oficio_cierto_net.gd` covers the lobby pick and a client's kit.

## Capabilities

- Added: `crafting-inventory` "A background's kit".
- Modified: `ui-shell` "Choosing a background"; `survival-meters` "A background's manía"; `guardacostas-stealth` "Spot meter"; `endings-progression` "Experiencia carry-over" (from la-herencia); `player-movement` "The attack button" (from la-pelea).

## Impact

- Data: `game/resources/backgrounds/*.tres` (kits, skill lines, the Músico's description, the Ex-militar's noise, the Pescador's water radius).
- Code: `BackgroundData` (`drain_away_from_water_tiles`), `Oficio` (`kit`, `_hand_kit`, `water_within`, the manía's water look), `SpotMeter.stealth_level_of`, `Pelea.noise_factor`, `Herencia.carries`, `OficioScreen` (kit line, `picked`, run-start heading), `TitleScreen` (Jugar solo asks first), `LobbyScreen` (oficio row), `GameShell` (hands both its settings).
- Tests: new `test_oficio_cierto.gd`, `test_oficio_cierto_solo.gd`, `test_oficio_cierto_net.gd`; re-pinned `test_title_screen.gd`, `test_recetas_de_oficio_solo.gd`, `test_la_herencia.gd`, `test_la_herencia_net.gd`.
