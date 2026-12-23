## Context

`NameTag` was a node of the world, under the sky's tint and over the weather. `LoadWait` is a layer over everything while `KeptIsland` makes an island.

## Reference games

- **Shattered Pixel Dungeon**: `ui/CharHealthIndicator.java` hangs a small bar over a hurt character and hides it at full health; `HealthBar.level` rounds a sliver up to a pixel. Borrowed: both; ours was already hidden at full health.
- **Brogue CE**: `IO.c` (`printMonsterInfo`) gives an ally the player's own kind of health bar in the sidebar. Borrowed: the friend's bar turns colour where the player's own does.
- **DCSS**: `tilereg-dgn.cc` draws the minibars over the tile, not under the dark. Borrowed: the marks over a body are not part of the light.
- **Don't Starve Together** (wiki page "Health"): friends' health shows only as badges at the edge of the screen. Rejected: our list has that too, but the one to run to is on the beach.

## Decisions

1. **Its own layer, over the dark and under the HUD.** The night, the squall and the fog are rectangles drawn over the world, so a material of its own takes the tint off a name and leaves the dark on it. The name and the strip stand on a layer that follows the view, over those and under the lines of speech and the HUD; they still go away with the player they belong to. A layer is also over what is said in the world, so a name gives way to a bubble that covers it.
2. **The strip grows upward.** It still ends on the head's anchor, so it covers no hair, and the name stands 3 px higher; the prompt, the hidden mark and the bubbles measure from the name and go up with it.
3. **The raft of the summary's strait**, twice its size: the same raft the player will see on the ninety miles.

4. **The notice moves, not the hands.** Which key throws which hand is read until one is thrown; a notice comes and goes, so it is the one that stands higher meanwhile. A dead player sees no notice at all today: their HUD hides the strip and the notices with it. Whether they should see some is left open in the task list.
5. **The menus' names for the keys**, because a player looks a key up there.

## Risks

- A name is easier to see at night. Only friends have one, and the crew list already says how they are.
