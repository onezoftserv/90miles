# Proposal: los-puntos

## Why

§14: "Each run also grants 1 Experiencia point per island reached, spent at the start of the next run on small permanent boosts". Fourth and last piece of the between-runs layer planned in `la-experiencia`: a choice the player makes between runs, so progress is something they steer, not only something that happens.

## What Changes

- **Points.** A run banks one point per island reached (the sandbar counts), at most 12 banked, in `user://perfil.cfg` (`puntos`). The summary says "Puntos de experiencia: +4 (tienes 7). Gástalos en Recuerdos."
- **Boosts** (`game/resources/puntos_tuning.tres`; a new boost is a data entry):

| Boost | Per rank | Cost | Ranks |
| --- | --- | --- | --- |
| Aguante | +10 s when you go down (and in a solo last stand) | 2 | 2 |
| Cuero curtido | thirst x0.95 | 3 | 2 |
| Soga | start with 1 rope | 2 | 2 |
| Pomo de agua | start with 1 cup of water | 2 | 2 |
| Chispa | start with a flint and steel | 4 | 1 |

- **Bought on the Recuerdos page**, a second column: the bank, each boost with its rank, a press buys a rank, "−" gives it back for its points (free re-spend between runs).
- **Applied by the host once a run**, sent with the rest of the profile's carry (`ask_carried` gains a fourth list, "id:rank"); the host keeps known boosts, each at most its top rank. A boost's downed seconds sit on top of the Experiencia level's whichever is applied first (`PlayerBody.boost_downed_s`).

§14's "+10 max thirst" and "+1 inventory slot" are not built: meters cap at 100 and the slot count is fixed on every peer's HUD; "Cuero curtido" and "Soga"/"Pomo" give the same kind of help through knobs that exist. "Start with a known plant" waits for plant identification to be kept per run.

## Solo

`test_los_puntos.gd`: banking, buying, giving back, the host's check, the page, and a solo shell with bought boosts and a run that banks its islands. `test_la_herencia_net.gd` checks a client's boosts on the host.

## Capabilities

- Modified: `endings-progression` ("Experiencia points").

## Impact

- New: `game/scripts/run/puntos.gd`, `puntos_tuning.gd`, `game/resources/puntos_tuning.tres`, `test_los_puntos.gd`.
- Changed: `perfil.gd`, `player.gd` (`boosts_applied`, `boost_downed_s`), `survival_meters.gd` (`thirst_boost_factor`), `experiencia.gd`, `coop_session.gd`, `recuerdos_keeper.gd`, `run_summary.gd`, `summary_screen.gd`, `recuerdos_screen` (.gd and .tscn), `test_la_herencia_net.gd`.
