# Proposal: el-cayo-real

## Why

`secret-cay` (#45) built the four secret items, concealment, hiding spots, the needle, the cay with its chest and note, and a pure existence roll, but "nothing reaches a real run yet": `SecretPlan` has no caller outside its tests and the cay is only a dev scene. The run seed now exists and the journey is built, so the two "Later" tasks can land: place the pieces in real runs, and take the party to the cay and back.

## What changes

- `SecretRun` (`scripts/secret/secret_run.gd`): on a run `SecretPlan` says holds the secret (1 in 3), the map lies on the lower of its two journey indices (2 to 5) and the compass on the higher. Seed 0 never holds it.
- Every journey island has a `SecretHunt` on every peer (created in `SandbarIsland.furnish`); the host lays the island's piece in `place_pickups` on a hiding spot from the island's seed. The compass hides by a spot of `compass_spot_kind` (palm) when the island has one, and the map's hint names that kind.
- `IslandTravel.secret_detour()`: once the party carries both pieces between them, on a journey island that is not the last and before any visit to the cay this run, `next_id()` is the cay (`cay_layout_id`). The cay keeps the index it was reached from and leads back to the journey's next island, as `secret-cay` already built.
- `SecretTuning` gains `cay_layout_id` and `compass_spot_kind`.

## Capabilities

### Modified
- `secret-cay`: "The pieces in real runs", "The crossing to the cay".

## Impact

`scripts/secret/secret_run.gd` (new), `secret_hunt.gd` (`place_one`), `secret_tuning.gd` and `.tres`, `sandbar_island.gd`, `island_travel.gd`. `test_secret_dev_scenes.gd`'s "real runs are unchanged" now checks the sandbar holds no piece.
