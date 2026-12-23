## Context

The host keeps every peer's checked pinta (`la-pinta`) and hands it to the spawner when the run begins; until then only the host knows them. `update_roster` and `receive_lobby` carry the names. `clean_roster` keeps the int keys with a text and drops anything else.

## Reference games

- **DCSS**: `startup.cc` (`_construct_save_games_menu`) puts the character's own doll (`ui::PlayerDoll`) before the words of each saved game. Borrowed: a player is their figure, not only their name.
- **Shattered Pixel Dungeon**: `scenes/HeroSelectScene.java` fills the screen with the picture of the hero picked (`background.texture(cl.splashArt())`) and changes it as you pick another. Borrowed: the choice is seen at once, on the screen where one waits to begin.
- **Brogue CE**: one player and no choice of figure; `MainMenu.c` has nothing like it.
- **Don't Starve Together** (wiki pages "Multiplayer" and "Character clothes"): the party gathers before the world begins, and what each one wears goes with them and is seen by the rest. Borrowed: the friends' looks before the run. Rejected: a preview each player has to open; here they all stand in one picture.

## Decisions

1. **A raft and not four portraits.** It says what is about to happen, it has room for exactly four, and an empty place on it asks for a friend better than a line does. It is seen as the game is seen, from above and a little in front, at the game's own pixels: figures of 16x28 on logs of 7 px.
2. **The names stay labels under it**, so they are read, translated and tested as before (`rows()`, `seats()`). Each has a quarter of the raft, 92 px: the longest name with "(anfitrión)" takes two lines.
3. **The looks go inside the roster**, under a key that is no peer. A new message changes the list of messages, and with it which copies can play together (`docs/v2/steam.md`). An older client drops the key; with an older host, a new client draws each one in their seat's usual look.
4. **The slots are dealt as `begin_run` will deal them**: what a peer kept from the run that ended, else the lowest free one, the host first and then the roster's order. A test spawns the run and compares.
5. **At most four shares a second.** Somebody holding an arrow in "Tu pinta" sends a change per step; the host sends the last one on every 0.25 s.
6. **Nobody aboard while the session opens**: the raft shows empty over "Abriendo la partida…".

## Risks

- A run gone on with (`seguir-juntos`) gives each one back the slot of that run; the lobby can show another colour of shirt for them until it begins. The look they picked is right.
- The phone version's layer reaches the lobby's buttons by name: they keep them.
