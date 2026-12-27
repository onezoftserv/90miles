> v2. The first of the ten changes of the challenges (`docs/v2/README.md` has the order). After the daily's ten. Nothing a player can reach until the first medida has its file (`operativo-nacional`, the next one): it is the window, the stamp and the machinery they all stand on. Written on 2026-12-23 against main at `7106203d`; check the file names again before starting.

## Why

Somebody who has landed knows the way. The next trip can bring new people and new things, but the rules are the ones they beat. A challenge changes one rule and lets them find the way again. The old spec names four switches in one line and says nothing of who picks them, how friends hear of them or what they are for.

And there is a joke waiting: at home, when life gets harder, it comes as a list of new measures. So a challenge is **una medida**: an official notice in formal Spanish, a plain line that says what changes, and what the player thinks of it. The difference is that this time nobody makes you.

## What Changes

- **A window, «Las medidas»**, opened from the one where you pick your oficio, and from the host's lobby. A list to tick, up to two; the ones that do not go together say so. Each says its notice, its answer, what changes and how hard it bites. The same window, to read only, opens from the run menu and from a guest's lobby: a name alone tells nobody what to do.
- **They open** when a trip of yours lands, or after five finished ones, because a newcomer may never land. Whoever comes from v1 with that behind them is told after their next trip.
- **What you get is a rubber stamp**, el cuño, with its own word for each (CIRCULE, FOTO MOVIDA), on the summary of every trip that lands with it and in Recuerdos. No points, no power, no longer list of keepsakes: with points people would play the hard ones only.
- **With friends** the host picks, everybody reads it in the lobby before setting out, whoever comes halfway reads on the way in its name and what it is, and everybody aboard gets the stamp.
- **"Otra vez" keeps them.** A trip from the title starts with none.
- **A friend's code may bring them** in its message. A trip with a code still counts for nothing, so there is no stamp there.
- **Under it all:** a medida is a file. The numbers it changes are written over the game's while the trip lasts and put back when it ends; what is not a number is a rule with a name that the code asks for. A trip without medidas is the game as it is, and a test proves it file by file.
- **Solo:** all of it, offline. The lone player is the host.

## Capabilities

### New Capabilities

- `medidas`: what one is, how many and which together, when they open, what they give, how the run says them. Each of the eight adds its own requirement here.

### Modified Capabilities

- `ui-shell`: ADDED "Las medidas", "Medidas before setting out", "Medidas at the end".
- `coop-networking`: ADDED "The host's medidas".
- `core-services`: ADDED "A kept run keeps its medidas".
- `endings-progression`: REMOVED "Challenges" (`medidas` says all it said, and the rest).

## Impact

- New: `game/scripts/data/medida_data.gd`, `game/scripts/run/medidas.gd` (static, no autoload), `game/scenes/shell/medidas_screen.gd` and `.tscn`, the folder `game/resources/medidas/`, `resources/medidas_text.tres`; `game/scripts/ui/medidas_art.gd`, `resources/medidas_art.tres` and the four sheets of `docs/v2/art/las-medidas.md`.
- Changed: `scripts/content/content_catalog.gd` (one more type), `scenes/shell/game_shell.gd` (`next_run`, `_build_run`, `_on_world_state`, `_end_run`, `_exit_tree`, `_collect`, `_restart_solo`, `_rematch`), `scenes/net/coop_session.gd` (`WORLD_STATE_TYPES`, `receive_trip`), `scripts/run/run_save.gd` and `run_save_keeper.gd` (`FORMAT` 3), `run_summary.gd`, `run_prize.gd`, `run_trail.gd`, `recuerdos_keeper.gd`, `libreta.gd` and `libreta_keeper.gd`, `scripts/crafting/crafter.gd` (a recipe that is closed), `scripts/components/inventory.gd` (a bag measured again), `clave.gd`, `share_text.gd` and `clave_screen.gd` (of `la-clave`), `oficio_screen.gd`, `lobby_screen.gd`, `title_screen.gd`, `pause_menu.gd`, `summary_screen.gd`, `lo_visto_page.gd`, `sight_picture.gd`, `prize_row.gd`, `scripts/phone/finger_menus.gd`; `tests/hooks/pre_run.gd`, `tests/helpers/run_bot.gd` and `tests/manual/run_bot_table.gd` (`--medidas=`), `tests/manual/coop_full_run.gd` (the same).
- A normal run does not change, and the release that first carries this plays with no older copy (as `que-viaje-es` D9 already says of kinds).
- Documents: `docs/GAME_DESIGN.md` §14, `docs/CONTENT_MANIFEST.md`, `docs/v2/daily-seeds-challenges.md`.
- About 1,450 lines: 610 of code and scenes, 560 of tests, 280 of texts and documents. One pull request.
