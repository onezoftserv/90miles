# Design: la-cura

## Decisions

- **Which slots.** Any item with a `CURE_STATUS` effect on an active status, read from data, not the sábila's id: an antidote or a later cure needs no code. The check rides the strip's dimming pass, which already runs again whenever `status_flags` changes, so it costs nothing per frame.
- **The look.** A 1 px frame in the HUD kit's green (the worn mark's colour, "this item matters now"), alpha 0.25 to 1.0 on a cosine over 1 s. A frame, not a hop: the hop already means "gained" (`el-pop`) and "chosen" (`la-mano`), and a repeating hop would read as a gain loop. Steady at 0.8 with "Reducir destellos".
- **Processing.** The slot processes only while a hop or a cure runs, as before.

## Reference games

- Brogue CE: the sidebar shows status bars with time left (`printMonsterInfo`), and the inventory screen does not mark cures. Rejected for the inventory: we already have the status rows (`hud-clarity`).
- Shattered Pixel Dungeon: the quickslot does not mark a cure either; the buff icons flash as they run out (`BuffIndicator` fading). Borrowed: a gentle fade, not a flash.
- DCSS: `poison_survival` warns in the status line when poison would kill. Not borrowed (our bleeding never takes the last point).
- Don't Starve Together (wiki page "Healing"): no item highlight; the player learns healing items by trying them. Rejected: our first-time-player review asked for the game to point at what helps.
