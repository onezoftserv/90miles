# Proposal: la-jefa-avisa

## Why

The harsh review of 2026-12-12 (main 8edb713) traced most careful solo losses to one silent rule. El tigre's launch ram (`el-tigre`) took 25 integrity off any raft launched from island 5 whenever the tiger was merely alive, at any distance and with nothing on screen (`launch_rammed` had no listener). Worse, the crossing then recorded the lowered integrity as what the raft *launched* with, so a raft mended to 100 no longer "set out whole" and lost the lashings floor (`amarras-que-aguantan`) the launch prompt had just promised ("Entera: las amarras aguantan."). With island 6's wear of 45, one sea hit then beached nothing, and the player spent 12 to 19 minutes rebuilding on the biggest, driest reef until thirst killed them.

Evidence (run bot, careful solo, `--sight=11`, seeds 1-20): 9/20 wins; 10 of the 11 losses arrived on island 6 with raft 0. Controlled seed 2 (identical through island 5): with the ram, raft 0 on island 6 and a thirst death; with `el_tigre.tres:vessel_damage=0` the raft arrived at 25, was mended and reached the Strait.

## What Changes

- **She follows the raft out, as a warned fin.** A raft that launches while el tigre hunts within her `hearing_radius_tiles` (14) of the launch point sets out with the integrity it had and carries one pass of hers at sea (`TigerPass`): a shark pass at `boss_pass_at_s` (9 s; moved past a squall's blow it would meet), warned 5 s ahead like any fin, shooed like any fin by a rider's 1 s hold, and unshooed it takes her `vessel_damage` (25) instead of a reef shark's 20. No rock, debris or flotsam comes within `boss_pass_clear_s` (2 s) of it, so one rider can answer her.
- **The lashings floor reads what the raft launched with**, before her pass: a raft that set out whole keeps its floor whatever she takes.
- **Out of her earshot, or driven off, there is no pass**, as her hint always said ("Sal con la balsa cuando no esté").
- **Said before and during:** the launch prompt adds "La Jefa ronda: te va a seguir" while she would hear the launch; at sea her fin's line is "¡La Jefa por la izquierda! ¡Espántala!" (or "derecha") instead of a plain fin's.
- **The boss bar moves under the HUD's rows** (`TOP_PX` 30 → 94): it drew its title over "Milla 50 de 90" and its line across the objective row. Its line now reads "Ronda el cayo: sigue la balsa que sale".
- Data: `CrossingTuning.boss_pass_at_s`, `boss_pass_clear_s`; `crossing_text.tres` `boss_west`, `boss_east`; `hud_text.tres` `tiger_near`; `el_tigre.tres` description and hint.

## Solo

Works with exactly 1 player, offline: the lone rider sees the warning, can launch out of her earshot or after driving her off, and shoos her fin alone at sea (no rock comes in her 2 s window). 1-player tests in `test_la_jefa_avisa.gd`.

## Capabilities

- Modified: `escape-routes` (el-tigre's "The tiger rams a launching raft" becomes "The tiger follows a launching raft"), `creatures-ai` (where the boss bar sits).

## Impact

- `scripts/ai/tiger_hunt.gd` (`ram_for(session, at)`, `rammer`), `scripts/routes/island_routes.gd` (`departure_ram`, no integrity cut), `scripts/crossing/tiger_pass.gd` (new), `scripts/crossing/crossing_plan.gd` (`boss_beat`), `scenes/crossing/crossing.gd` (`launch(..., tiger_hit)`, `boss_pass`, `boss_hit`, `shark_hit_for`, play state "boss"), `scripts/crossing/creature_threats.gd`, `scripts/crossing/scripted_threats.gd`, `scenes/crossing/crossing_hud.gd`, `scenes/shell/game_shell.gd`, `scenes/ui/interact_prompt.gd` (`tiger_lines`), `scenes/ui/boss_bar.gd`.
- Network: the play state gains "boss" (an int, read only when it names a shark pass of the plan). No new message, node or autoload.
