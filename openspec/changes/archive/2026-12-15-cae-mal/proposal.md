# Proposal: cae-mal

## Why

The harsh review of 2026-12-12 (main 8edb713, systems finding 1) found that the items promise harm the simulation never does. `EffectApplier._apply_status` warns and returns for every status but HALLUCINATING, so:

- raw fish, crab and jutía (0.3), canned meat and turtle eggs (0.2) carry an `APPLY_STATUS POISON, HEALTH −20 over 30 s` that never lands. Their descriptions say they sometimes go bad ("a los demás, a veces sí", "a veces cae mal"), noni's says it "quita el veneno", and the fire and the caldero lose their main reason: fish is 30 hunger raw against 35 cooked;
- an oyster pulled without gloves never cuts, though its description says it does and the effect is in its data;
- the guao's touch never burns ("El que lo toca se acuerda de él to' el día"), and sábila's "pa' la quemadura también sirve" cures a status nothing gives.

The item card, built to be the honest source of truth, is the main liar.

## What Changes

- **Poison, burns and cuts from items happen.** An `APPLY_STATUS` of POISON, SUNBURN (a burn on the skin) or BLEEDING starts the status for the effect's `duration_s` (the status's tuned time when it names none) and, when the effect's meter is HEALTH, takes its `amount` of health evenly over that time. The drain never goes below the bleeding floor (1), so it never downs or kills and names no cause. Starting it again restarts its time. A cure (noni for poison, sábila for the burn and bleeding) ends it and its drain.
- **An effect's own conditions hold first**: the oysters cut a taker who carries no hand protection; gloves stop it. The chance is rolled after.
- **The guao burns the skin**: its touch is SUNBURN ("quemadura"), 10 health over 20 s, which sábila cures. The English word for that status becomes "burn".
- **The meters panel shows "Envenenao" and "Quemao"** while those drain, under the other status rows.
- **The card says the risk**: a use that may poison reads "A veces veneno"; one that always does reads the status's word.

## Solo

Works with exactly 1 player, offline: statuses are the host's and a lone player is the host. 1-player tests in `test_cae_mal.gd`.

## Capabilities

- Modified: `crafting-inventory` ("Visions from items").
- Added: `crafting-inventory` ("Harm from items"), `survival-meters` ("Poison and burns drain health"), `inventory-hud` ("Poison and burn rows", "The card says a status's risk").

## Impact

- `scripts/crafting/effect_applier.gd` (`DRAINING`, `_apply_status` checks conditions and starts the drain), `scripts/components/survival_meters.gd` (`start_draining_status`, `status_drain_per_s`, `_drain_statuses`), `scripts/ui/effect_line.gd` (APPLY_STATUS words), `scenes/ui/meters_hud.gd` and `.tscn` (two rows), `scripts/data/data_enums.gd` (SUNBURN documented).
- Data: `items/guao.tres` (SUNBURN, HEALTH −10 over 20 s), `hud_text.tres` (`effect_maybe`; "burn" in English).
- Network: none new. Status flags are already synced; the drain is the host's, as bleeding's.
