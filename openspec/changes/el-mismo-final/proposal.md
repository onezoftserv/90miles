# el-mismo-final: everybody reads the same ending

## Why

The co-op pass of 2026-12-22 ended a run in seven ways (everybody dead, everybody ashore, half and half, one alone, sent back, staying with the family, and a party that left in two goes) and compared the summary of the host, a player who dropped and came back, and one who joined late. All matched but one: with Tomás asking to stay on the last island and the last player on it dying there, the host read that he stayed and the others that he was left behind. Their cards missed his wave, counted a companion lost, and could name another ending.

## What Changes

- The host tells every peer, and every joiner, when a companion asks to stay.
- `tests/manual/coop_endings_probe.gd` ends a run each way and compares the summaries, by hand.

## Impact

- Specs: endings-progression.
- Code: `CompanionKeeper`.
- Solo: nothing changes and nothing is sent.
