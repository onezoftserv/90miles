# Proposal: el-almendron-hundido

## Why

escape-routes "Almendrón capture" says the chain rows that offer the almendrón require `almendron_hundido` unset, and `balsero-lore` left the gate and its test as task 9b.1. The flag has been set by `la_captura` since `guardacostas-capture`, but `ChainRouteEntryData.extra_requirements` was never read, so a party sent back after its car went down was offered the car again.

## What Changes

- **The rows carry the gate.** Every row that offers the almendrón (`reef_traps`, the resort variant of `storm_family`, the fishing village `coast_cay_caserio`) gets `extra_requirements` = FLAG_SET `almendron_hundido`, negated.
- **The island reads it.** `IslandRoutes.closed_by_run(record, chain, rows)` lists the routes a row shuts for this run: a FLAG_SET condition in a row's `extra_requirements` is read against the run's flags (with `negate`). The island's own rows, its variant's, the chain's and the chain's variants' are read. `IslandRoutes.setup` leaves a shut route off `offered`. Other condition kinds stay a starter's requirement (still unread at the start, as before).
- No spec delta: the requirement and its scenario are already in `openspec/specs/escape-routes/spec.md`.

## Solo and party

The gate is a run flag, the same for every peer and for one player. Solo: a capture after the car crossing sets the flag and the island offers the raft and never the car.

## Not changed

The generator's route roll, island hashes and texts (the gate acts on what the island offers, not what it rolls).
