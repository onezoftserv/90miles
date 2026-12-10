# Proposal: teammate-pointers

## Why

In co-op the view follows your own player, so a teammate who walks off is gone from the screen, and a downed one, who has 90 s to be dragged to shade and given water, has to be found by guessing. The teammate block says "Caído" but not where. The study of Don't Starve Together (`docs/REFERENCE_DST.md`, engagement review "Off-screen teammate pointers") lists edge-of-screen pointers at other players as the cheapest fix. The HUD already has one such arrow, for the raft site (`hud-clarity`); this change adds the same for teammates.

## What Changes

- **An arrow per teammate out of view.** While a living teammate on the same island has their centre off screen, the local player's HUD draws a 9×9 arrow pointing at them, where the line from the view's centre to them crosses the raft-site arrow's frame (8,96) to (632,300), in the same eight directions and with the same two kit icons, tinted green (the raft-site arrow stays yellow).
- **A downed teammate stands out.** Their arrow is red and blinks between red and yellow three times a second (steady red with "Reducir destellos" on), and their name is written beside it on the inner side, in the alert red with the dark outline.
- **It never covers anything.** A pointer whose place touches a HUD window, the raft-site arrow, another pointer or a name steps along its edge of the frame, 11 px at a time and up to 6 steps each way, to the nearest clear place; with none it is not drawn. Downed teammates are placed first. A name that would touch something is left out and the arrow stays.
- **When it hides.** No pointer for a teammate in view, dead, on a crossing or not drawn; none at all while the local player is at sea, or under the crafting list, a sign note or a full screen (the raft-site arrow's rules).
- Drawing only, on each peer, from positions and states every peer already has. The numbers and tints are `game/resources/teammate_pointer_tuning.tres`.

## Solo

There is nothing to show: a one-player run has no teammate, and no rescued companion NPC exists in the code yet (`game/scripts/npc/` holds only the keeper and its look data; `CompanionData` is content with no body in the world). The control is in the HUD and draws nothing; the raft-site arrow works as before. When companions get bodies, the solo case becomes "points at a companion who has fallen behind" by adding them to `TeammatePointers.targets()`. `test_teammate_pointers.gd` runs with exactly 1 player, offline.

## Calls made without the owner (review after playing)

1. Green for a teammate on their feet, so three arrows on one edge are not read as three raft sites.
2. A blocked pointer slides instead of hiding (the raft-site arrow hides), because a downed teammate's arrow matters more than a tidy edge.
3. No distance number and no pointer for a teammate at sea.
4. A dead player who is watching a teammate gets pointers too, relative to the view they watch.
