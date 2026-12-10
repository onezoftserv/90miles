# Proposal: cocos-al-viento

## Why

A squall today is something to wait out. The DST study lists "Cocos al viento" (wave 3, after the squall pressure): the gusts should also give something, with a small risk, so that the minute of warning and the two minutes of rain have a reason to stand near the palms instead of only under a roof.

## What Changes

- **The wind shakes the palms.** From a squall's warning (the dark line) until the squall ends, a palm that still holds a coconut and stands within 9 tiles of a living player now and then lets one go: the first 6 to 14 s into the gusts, then every 18 to 34 s, at most 3 per squall on an island.
- **A shadow warns.** A round shadow shows on a dry cell beside the palm and grows in three steps for 1.8 s; the coconut is drawn falling for the last third of a second; then it lands with a thud.
- **Free water.** The coconut is taken from the palm (so the island's total is unchanged; what is free is the climb) and laid as an ordinary pick-up by the host through `CoopSession.spawn_pickup`.
- **A small knock.** From the third island on, a player standing where it lands loses 6 Salud, never below 10: a coconut never downs anyone. On the first two islands nobody is knocked.
- **Clients only draw.** The host tells each client where and when; a client lays nothing and takes nothing from its palm (the palms' counts already sync).

## Solo

One offline player stands by a palm in the gusts, sees the shadow, steps aside or not, and picks the coconut up. No rule needs a teammate. `test_cocos_al_viento.gd` runs with exactly 1 player, offline.

## Numbers (provisional, all in `game/resources/coco_drops.tres`)

| What | Value |
| --- | --- |
| Weather | squall (warning and blow) |
| First drop | 6 to 14 s into the gusts |
| Between drops | 18 to 34 s |
| Most per squall | 3 |
| Player within | 9 tiles of the palm |
| Warning | 1.8 s |
| Knock | 6 Salud within 0.6 tiles, floor 10, from island 3 |

## Calls made without the owner (review after playing)

1. The coconut comes off the palm's own count. A squall adds no water to an island; it saves the climb (5 energy) and moves the coconut to the ground.
2. Only palms near a player drop, so nothing falls unseen at the far end of the island.
3. The knock has a floor and no death cause of its own.
4. No joiner catch-up for a shadow: it lasts under 2 s.
