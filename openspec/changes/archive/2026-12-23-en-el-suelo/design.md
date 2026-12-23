## Reference games

- **Shattered Pixel Dungeon** (`WndResurrect.java`): a hero who dies with an ankh is stopped by a window that says what can be done now. Borrowed as the idea that the last chance is told at the moment it is there; not the window, for our seconds run and the world does not stop.
- **Brogue CE** (`Time.c`, `handleHealthAlerts`) flashes the share of health left over the player at a few thresholds, and **DCSS** (`player.cc`, `flush_hp`) writes a warning line. Both warn before; we already do (the meters' colours, the voices). Neither has a state between hurt and dead.
- **Don't Starve Together** (`docs/REFERENCE_DST.md`, "Telltale Heart", "Health"): a dead player is a ghost until a friend brings them back, and with everybody dead a countdown on the screen ends the world. Borrowed: the seconds are shown, and the case of nobody left standing is its own.

## Decisions

1. **The goal row**, not a new window: it is where the game says what to do now, it is always in view, and no paper covers it. It turns yellow because its seconds are counted. It says "pide agua" while a friend stands, because the quick chat has "¡Agua!" for it.
2. **What it promises is checked.** "Tómate algo" only when something in the bag would go through this second (a coconut needs a blade); otherwise the row says there is nothing to drink, which is the truth.
3. **The hand goes to the cup once**, when the player falls with nobody to come. Twelve seconds are few to read the bag, and no other item can be used then anyway. They may still pick another slot.
4. **Nobody left standing** counts the dead, those on the ground, captives, the disconnected and whoever has left the island. The seconds stay the 90 of a party: only who may give the water changes. The rejected choice was to end the run at once when everybody is down; a cup in the bag is a better story.
5. **At sea** nobody drinks, so the row says to hold on till land.

## Solo

The 12 seconds of one player alone are the main case; the tests are 1 player, offline, plus two in one session.
