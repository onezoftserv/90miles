# Design: toc-toc-en-el-telefono

## Reference games

- **Shattered Pixel Dungeon**, **Brogue CE** and **DCSS** are played by one person, with nobody to wait for. Nothing to borrow.
- **Don't Starve Together** goes through its maker's servers, which hold the door for whoever is late ([Don't Starve Together](https://dontstarve.wiki.gg/wiki/Don%27t_Starve_Together)). Ours has no server, so the phone itself has to stay awake at the door.

## Decisions

**D1. A join under way counts as company.** `PhoneNap` asked whether the game is online, and while a friend knocks it is not: no connection exists until the host is heard. The shell knows that a join is under way, for ten seconds with an address and for ten minutes with a "Toc, toc", so that is what is asked.

**D2. Nothing runs behind the other program.** Android could keep a game alive out of sight with a permanent notice and one more permission. For one minute in a chat that is too much to ask of a player, and "Tus datos" would have to explain it. The words say to come back, and the message is good for ten minutes, so the minute away costs nothing.

**D3. The way back of `toc-toc`, after a call too.** A friend whose line dropped has the same port to go out by for as long as the body waits. `join_again`, which a phone uses after 8 s away, now starts that wait as well.

**D4. By the phone's data the door is not shut, only spoken of.** The share of friends whom a mobile network lets through this way is small and not none, so "Mandar toc, toc" stays. What the window must not say is "tu router no contesta: con tu IP basta", which is what it read with no router at all. The phone looks again every two seconds, as the lobby does, because the Wi-Fi has no address yet at the moment the player comes back from the settings.

**D5. One warning, not a question.** A window over a window for one press too many is more to read and to press than the press itself. The line stands where the player is already looking, and it says what the next back does. The gesture, a gamepad's B and the button in the bars arrive as the same press, so all three are warned; "Volver", which says what it does, is not. Each trip out of the game has its own warning, since the back too many comes on the way in, before anything on the screen is read.

**D6. The minute of silence is said and not mended.** Both games call each other in turns by the clock (`toc-toc`, decision 8), and a phone that comes back in the quiet part waits up to 46 seconds. Calling at once on every return would spend the friend's router's patience at the wrong time, so the words say how long it may take.
