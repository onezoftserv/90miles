# Design: el-cofre-del-capitan

## Context

See proposal.md for why. What this builds on:

- **Set pieces with choices** (`la-balsa-en-la-sala`): `SetPieceData` with its `ChoiceData`, the site on every peer (`SetPieceSite`), the panel, the host's decision, the run flag that keeps it closed, and the state a joiner gets. A drawn island names its pieces' cells in `set_piece_cells`.
- **The ship's plan** (`el-casco-por-dentro`): `HullPlanData` with rooms and named spots, stamped by `FreighterPainter`.

## Goals / Non-Goals

**Goals:** one choice in the cabin that a lone player and a party both have to think about, from data the game already reads.

**Non-Goals:** a general vault (`PoiData.vault_loot` stays unused); a key; a fourth drawer; a use for the chest in the run bot.

## Decisions

**D1. One lock, three drawers, one panel.**
- The chest is a set piece with three choices, each giving one item to whoever opens it. A choice closes a set piece already, so "the others lock" needs no new rule, and the host already settles two hands on two drawers at once.
- The three things are named in the panel before the choice. A choice between unknowns is a dice roll.
- **Borrowed:** Brogue's item library (`GlobalsBrogue.c`, "Mixed item library": each thing on an altar in the open, and taking one shuts the cages over the rest) and SPD's `CrystalVaultRoom.paint` (two prizes seen through crystal, and one key). DCSS's scroll of acquirement (`acquire.cc`, `AcquireMenu`: a short list, take one) is the same rule as a menu. DST has no such chest: its Ornate Chest (wiki page "Ornate Chest") is a trap sprung by opening it, and we want the player to stop and think, not to flinch.
- **Rejected:** Brogue lets you put a thing back and take another. Here the latch falls for good, which is the captain's joke and saves a rule. SPD's locked room and its key: the rotten passage is the lock. SPD's `CrystalMimic`: one bad surprise aboard is enough.

**D2. What the three are worth.** Island 5 is two crossings from the end, so each has to pay at once.
- *Binoculars:* the swim to the next island on a clear day, with no raft. They were free on the floor before.
- *Cast net:* food in the shallows, crabs at night. For a party that lives off the reef.
- *Solar charger:* Ánimo every clear day, and Yunior's phone call. Without him it was a trinket worth 3 to Ramón, so nobody would have picked it.

**D3. The charger's music.**
- The design doc's "charges the phone over a full day" asks a player to stand still for twelve minutes. The use is 10 s, once a day, by day under a clear sky (the weathers where the binoculars see), for every player within 5 tiles. +6 sits between the milordo (+3, spends sugar) and the botija (+5 or +10, wants a fire and makes a noise 8 tiles wide).
- It is never spent, so using it never takes Yunior's errand away.
- It makes no noise. The botija is the loud one.
- **Borrowed:** DST's "One-man Band" and "Phonograph" wiki pages: music as a thing you carry that lifts whoever is near. Ours has a day's limit instead of a meter of its own wear.

**D4. Where it stands is not written down.** The island's text says where the ship's POI lies, and the plan says where the chest is from there. `IslandLayoutWriter.dress` works out `set_piece_cells`, on the host when the island is made and on a client when it reads the text. The placer keeps the cell free of loot.
- **Rejected:** a `piece` line in the text: one more key to check in what a client reads, for something it can work out.

**D5. The drawing.** `SetPieceLook` paints a building and `SetPiecePeople` paints people, so a thing of its own gets `SetPieceProp`: a sheet with a frame for shut and one for each choice. The open drawer says what was taken to whoever comes later.

## Risks / Trade-offs

- [The run bot uses no set piece, so it loses the binoculars it used to pick up] → measured heading the wreck before and after; a player only gains.
- [A player who comes for the binoculars route must cross the passage and choose] → the raft always leaves this island, and its parts all lie on it.
