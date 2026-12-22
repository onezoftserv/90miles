## Why

Set piece 2 of `docs/ISLANDS.md`, "The other raft": a raft of 3 NPC balseros beached and arguing; they need a mechanic, you need their tubes. It waited for NPC balseros, which `los-otros-balseros` built.

## What Changes

- On one island in five from 2 to 5, once a run, three people argue beside their broken raft and its dead washing-machine motor. Their lines fly from one to the next while a player is near.
- **Fix it:** a Mecánico (or Papo) in the party, or four nails, start the motor. They pay with their two spare tubes and 10 Ánimo.
- **Rob them:** a 2 s hold on the two tubes, −20 Ánimo for everybody on the island.
- Either way they are in the credits.
- `BalserosData` learns a group that does not trade, a beached raft, a favour paid out of the pile and an argument. An NPC's spawn rule can name which palm it stands by.

## Capabilities

### New Capabilities

### Modified Capabilities

- `npcs-dialogue`: set piece 2.
- `art-pass`: the broken raft ashore.

## Impact

- Code: `balseros_data.gd`, `balseros_keeper.gd`, `npc_keeper.gd`, `npc_spawn_rule_data.gd`, `scenes/npc/balseros_raft.gd` (new).
- Data: NPC `los_del_motor`, its dialogue, looks and files, set piece `other_raft`.
