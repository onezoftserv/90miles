# Proposal: de-que-fue

## Why

The 2026-12-12 harsh review and the thirst thread's run-bot tables both met deaths that read "Murió (causa desconocida)" with the line "Nadie sabe bien de qué fue". They were not unknown: a swimmer cut on a rock or hit by floating wood in a crossing, food eaten podrido, and the manzanillo all take health, and all of them recorded `other`. The rock is the commonest: on the last crossing a tired swimmer at low health meets a rock lane and dies, and the summary shrugs. A death the game cannot name teaches the player nothing and reads as a bug.

## What Changes

- Four new cause ids, each with a Spanish label and its own one-liners: `rock` ("las piedras"), `debris` ("palos en el agua"), `rotten` ("comida podrida") and `poison` ("veneno").
- A crossing's rock and debris name themselves when they cut a swimmer.
- An effect that takes health names its cause in its data (`EffectData.cause`). The manzanillo names `poison`, and the podrido harm in the food tuning names `rotten`. The meters carry the cause through a loss spread over time.
- The content check refuses an effect that takes health and names no cause, or names something that is not a cause.
- `other` stays for a loss that names nothing, so old data and tests still read as before.

## Solo

Works with exactly 1 player, offline: `test_de_que_fue.gd` kills a lone swimmer with a rock and with floating wood in a swim crossing, and a lone player on land with rotten food and with the manzanillo, and reads each cause, its label and its line.

## Capabilities

- Modified: `survival-meters` ("Cause ids"), `endings-progression` ("Death one-liners").

## Impact

- Code: `death_cause.gd`, `meter_over_time.gd`, `survival_meters.gd` (`add`, `add_over_time` and `_add_raw` take a cause), `effect_data.gd` (`cause`), `effect_applier.gd`, `content_validator.gd`, `crossing.gd` (`_cut_swimmers`).
- Content: `death_one_liners.tres` (9 new lines), `manzanillo.tres`, `food_tuning.tres`.
- Tests: `test_de_que_fue.gd` (new), `test_death_lines.gd` (31 lines now).
