# Proposal: smouldering-scrub

## Why

Midday is the quiet stretch of an island stop: the sun costs water and nothing else asks for attention. And a fire only matters to the patrol while it burns; once it is out, having lit it has no tail. The study's "Smouldering scrub" (engagement review) asks for a small midday job with a real stake: smoke that draws the dinghy squad unless somebody walks over and stamps it out.

## What Changes

- **A patch of scrub starts to smoke.** At midday, in dry heat (not in a squall, not on a cool day), from island 2 on, the host rolls every 30 s: 20 % when a fire has burned on this island (the patch then starts within 6 tiles of where it burned, when scrub is there), 5 % otherwise. At most one patch a day, and never two at once. It starts in scrub at least 4 tiles from every player and, when it can, within 16 of one.
- **A window to stamp it out.** For 45 s it only smoulders: a thin pale column anyone can read from across the island. Holding interact on it for 2 s ("[E] Pisar el humo") puts it out, and nothing comes of it.
- **Left alone, it flares.** The column turns tall and dark and for 75 s it is smoke exactly like a fire's: a patrol boat in sight alerts on it by its ordinary smoke rule (by day, within 6 tiles of the sea; once a lap), which lands the squad where it can, and the squad searches the smoke first. Stamping it out late still ends the smoke.
- **A squall puts it out** after the weather's own time (5 s), and it burns out by itself after the 75 s. Leaving the island leaves it behind.

## Solo

One offline player walks to the column and holds interact; the hold is the same 2 s for one player or four, and the window (45 s) is longer than the walk across a reef. Tested with exactly 1 player, offline (`test_smouldering_scrub.gd`), plus host and client (`test_lights_net.gd`).

## Numbers (provisional, all data: `smoulder_tuning.tres`)

| What | Value |
| --- | --- |
| First island | 2 |
| Roll | every 30 s of midday; 0.2 after a fire, 0.05 without |
| A day | 1 patch at most |
| Place | scrub; 4 to 16 tiles from a player; within 6 of a burned fire |
| Window, then smoke | 45 s, 75 s |
| Stamp hold | 2 s |

Midday lasts 120 s, so a day sees four rolls: about 59 % after a fire, 19 % without.

## Calls made without the owner (review after playing)

1. **The existing smoke rule, unchanged.** A flared patch joins the lit fires on the host, so the patrol, its once-a-lap memory and the squad's "fire first" search need no new code and no new numbers. A patch deep inland (more than 6 tiles from the sea) therefore draws nobody, as a fire there would not.
2. **No HUD line and no sound.** The column is the tell. A notice and a crackle are open tasks.
3. **Stamping costs nothing** (no burn, no energy): the cost is the walk and leaving what you were doing.
4. **"A fire burned here" means any lit fire seen on this island this stay**, still burning or not; the fogatica leaves no embers to read.
5. **Islands with no scrub never smoke.**
