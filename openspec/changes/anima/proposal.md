# Proposal: anima

## Why

A co-op player who dies watches the rest of the run, sometimes for twenty minutes, with quick chat as their only way in. The DST study's "Ánima" row asks that the dead still matter a little: small, harmless things for the living, so the player stays at the table and the party feels someone is still looking out for them. Nothing here is a joke about the dead; an ánima helps quietly.

## What Changes

A dead co-op player who is watching a living teammate has three keys. Each asks the host, which decides; an ask too soon, too far, or with nothing to do is simply not answered.

- **Señalar (interact).** A faint pale ring shows for about 2.5 s on every peer at the spot the dead player looks at. Cooldown 6 s.
- **Avisar (use).** If a threat (a hostile creature or a patrol) is within 6 tiles of the spot, the living see a cold gust of pale streaks blow across it from the threat's side, with a quiet cue. If no threat is there, nothing happens and nothing is spent: a warning is never false. Cooldown 20 s.
- **Arrimar (give).** The small loose pick-up nearest the spot (within 1.5 tiles; weight 1 or less; a stack of 3 or fewer; nothing that takes a hold, nothing concealed) moves 12 px toward the nearest living teammate, never onto water. Cooldown 30 s.

The spot is the mouse's place in the world, or the walk stick's lean on a gamepad, and must be within 9 tiles of a living teammate in play. Any two things are at least 2 s apart. One hint line shows above the watching line.

**Never:** damage, block, take, open, wake, make noise, move a player, a creature or a structure. The only thing in the simulation an ánima changes is where one small pick-up lies, by less than a tile, toward a teammate.

## Solo

Nothing changes with exactly 1 player: a dead solo player's run is over and goes to the summary, so there is nobody to help and no ánima. The host refuses every ask when no other player is alive and in play, the solo HUD has no ánima keys and no hint, and nothing is sent.

## Numbers (provisional, all data: `anima_tuning.tres`)

| What | Value |
| --- | --- |
| Cooldowns: point, warn, nudge | 6 s, 20 s, 30 s |
| Gap between any two | 2 s |
| Reach from a living teammate | 9 tiles |
| Warn radius | 6 tiles |
| Nudge: reach, distance, weight, stack | 1.5 tiles, 12 px, 1.0, 3 |
| Mark: time, strongest alpha | 2.5 s, 0.55 |

## Calls made without the owner (review after playing)

1. The study's row suggests about three haunts that touch the world (a fire flickers, a gull is spooked, a palm rattles). The brief asks for point, warn and nudge, harmless and rate limited; those are built, on cooldowns rather than a fixed count, so a long watch stays worth watching.
2. The nudge goes toward the nearest living teammate, never where the dead player aims, so it cannot be used to push things away or into the sea.
3. A warning with no threat costs nothing, so the dead player can keep checking; the request itself is rate limited like every client ask.
4. The gust's sound is a cue id (`anima_gust`) the sound bank does not have yet: it is silent until a sound is made for it.
