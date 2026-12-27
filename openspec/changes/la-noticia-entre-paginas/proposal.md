## Why

A whole run read picture by picture (2026-12-23, seed 5401, Spanish, two players) lost two lines that matter on every landing. The row at the bottom says, one page after another, the way off the island has and the fork ahead. In the middle come two pieces of news, said once: the level gained at sea, and "Con el arribo se aflojaron las amarras: 35 menos a la balsa. Se remienda con soga y un palo." Both came up for one frame and the next page went over them. On island 2 the second one was read after the raft had been mended, on islands 4 and 5 nobody ever saw it.

The same run said the hurricane twice: "El cielo se puso negro de un golpe. Ahí 'tá el ciclón." and "¡Ahí 'tá el ciclón! Pa' dentro, o pa'l hueco."

## What Changes

- News on show has its time before the next page. A danger still goes over both at once.
- What the landing cost the raft is not said to whoever has already mended it.
- The line for the first hurricane a player ever sees says something else than the warning said beside it.

## Capabilities

### Modified Capabilities

- `inventory-hud`: news is read between two pages.
- `ui-shell`: a raft mended first needs no telling; the storm is announced once.

## Impact

`game/scenes/ui/notice_pages.gd`, `hud_notice.gd`, `landing_wear.gd`, `game/resources/creatures/el_ciclon.tres`. Each player's own screen: nothing on the wire.
