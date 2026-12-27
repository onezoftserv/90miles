## Why

In a long test on a Windows laptop, 2 of the first 76 bot runs stood on an island until the two-hour limit. One was replayed: alone on island 5, its raft lost at the landing, the careful bot lacked one rope. Rope lay in four places. It had walked to each with a full bag, and an item it fails to take is left for the whole stay. A person puts something down; the bot stood beside the site for an hour and a half, healthy. The balance tables count such a run as lost.

In 172 more runs with that mended, one still stood for 5,800 s: its raft was too loose to set out, and the rope to mend it had been left behind.

## What Changes

- **The bot goes back with room.** When the raft lacks a part, or is too loose to set out and lacks what mends it, and every one of its kind that lies about was left for want of room, the bot puts something down, as it does for water (`vale-la-pena`), and fetches the nearest.
- Nothing in the game changes.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `build-verification`: a new requirement for the run bot.

## Impact

- `tests/helpers/run_bot.gd`; `tests/unit/test_la_jaba_llena.gd`. A run in which no raft part was left for want of room plays exactly as before.
