## Why

A bottle fished out of the sea at mile 68 went into the libreta under "Milla 52", the last island's mile, while the HUD above it said 68. Seen in a whole run looked at shot by shot. The page is kept, read again in the run menu and on the ending's card, so the wrong mile stays.

## What Changes

- A line written during a crossing goes under the miles sailed so far, the same number the HUD shows.

## Capabilities

### Modified Capabilities
- `libreta`: notes written at sea carry the mile at sea.

## Impact

`Libreta.write_note` and `LibretaKeeper.note`. Local to each player; nothing on the wire.
