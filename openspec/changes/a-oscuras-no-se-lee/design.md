## What was wrong

`HudNotice._process` counted its seconds whatever the shell's fade did. The flood's, the hurricane's and the landing's watches already ask `RunHud.screen_covered` before they speak; the row that everything else writes on did not. `RunHud._on_robbed` marked the tip as told when it was written, not when it was read. Found by timing every line on the screen in three drawn runs.

## Reference games

- **Brogue CE** (`IO.c`, `displayMoreSign`): a level's first lines wait for the player before anything covers them. Borrowed: what is said on arrival is still there when there is something to see.
- **Shattered Pixel Dungeon** (`scenes/GameScene.java`, `create`): the lines about a new floor are written to the log once the scene is up. Borrowed the order.
- **DCSS** (`message.cc`, `flush_prev_message`): lines alike are joined into one. Borrowed for the gulls: one line that keeps the tip.
- **Don't Starve Together** (wiki, "Characters"): nothing is said until the screen has opened on the new world. The same.

## Decisions

1. **The row holds its clock** in place of every writer waiting: there are thirty of them.
2. **A sleeper's closed eyes count too**: what happened while they slept is read when they wake.
3. **The tip goes with every theft until its line leaves the row**, and then never again in the run, as before.

## Solo

Both tests are one offline player.
