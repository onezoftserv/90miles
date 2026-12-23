## Reference games

- **Shattered Pixel Dungeon** (`StatusPane.update`): under a third of health the portrait turns red and pulses faster the less is left. Borrowed: it lasts as long as the danger does and grows with it. Not borrowed: only a corner of the screen says it; ours already did that.
- **DCSS** (`player.cc`, the `hp_warning` option): one message when health falls under 30%. We have the line the player says and the sound (`health_low`); neither lasts.
- **Brogue CE**: the health bar and a message. Nothing to add.
- **Don't Starve Together** (wiki: Overheating, Hunger): as heat nears the point where it hurts, the edges of the screen turn and stay turned, with a second ring once it does. Starving only makes the meter flash. Borrowed: the edges for a danger that lasts, deeper as it nears. Ours is for Salud, whatever is taking it, because that is the one that ends the trip.

## Decisions

**D1. A second overlay.** `HurtOverlay` is the hit's flash and keeps its own strength, so a hit still reads over the red that stays. Both are the same shader; the one that stays reaches in 40 px, the flash 24.

**D2. Sooner while something is taking it.** 25 is where the bar turns red and the heart sounds. With thirst at 0 Salud goes at 2 a second, so 25 would be 12 s. The HUD already knows when a drain is on (the glow round the bar), so it starts at 40 then.

**D3. It breathes, slowly.** A turn every 1.6 s and never all the way out, so it is not a flash. Steady with the setting on.

**D4. Under the windows.** Behind the HUD and the blur's bubbles, over the world, like the flash.

**D5. Alone and with others.** It is the bound body's: the player's own, or the teammate being watched.
