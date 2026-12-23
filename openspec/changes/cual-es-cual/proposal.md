# Proposal: cual-es-cual

## Why
Four players, in four windows and in both languages, looked for each other for a whole trip. Up close and by day each one is told by the colour of their clothes. Everywhere else they were not:

- **Two came out the same without meaning to.** Whoever picks the hair of somebody else's usual look, or a man in the seat of a woman, ended up a double of a friend. In the water and in the dark the hair is all that is seen.
- **A look did not last.** When one friend left the lobby to change something, everybody after them moved up a place: other clothes, another colour, and whoever had picked no look another body. The next evening the colours went by who came in first.
- **Nothing said who was who where the clothes are not seen.** Three heads in the water, a figure outside the light of the fire, a shape in the fog. The names over the heads showed only on whoever was hurt, all in the same cream.
- **The map had one dark pin for all of them.** With three friends on the island it did not say whose was which.
- **The crew list was in another order on every screen,** so "the second one" was a different friend for each player.
- **On the raft the four stood 8 px apart** and the two in front hid the one behind them.
- **Names.** "jose" and "José" both went aboard as they were. "José Luis" and "José Ángel" were both "José" on their arrows, and Yuni, Yoel and Yanet were all "Y". A name copied with its accent in a separate piece drew an empty box. A player called "Salir" read "Exit" on an English screen.
- **With a controller, Down from "Tu pinta" landed on "Cerrar partida",** one press away from sending everybody home.

## What Changes
- Whoever picked no look is never dealt a friend's hair, in the lobby or on joining a trip: the host deals their usual look with another one. A look somebody picked is never changed; "Tu pinta" shows the friends aboard and says whose hair one has.
- Each friend keeps their place, and with it their colour, for as long as the party lasts and the next time they play with the same host.
- A friend who cannot be told by their clothes (in the water with another friend about, in the dark of an island, in the fog) has their name over their head, in their colour. So does a dead friend's crab.
- The map marks each friend with the square of the crew list, and its legend says their names.
- The crew list, the lobby's raft and the legend go by the same order on every screen. A small arrow says which figure in the lobby is one's own.
- The party starts a crossing further apart, as far as a worn raft has boards; whoever comes aboard at sea stands where there is most room, and the companions sit further out.
- Two names that differ only in accents or capitals are told apart by a number. A name cut short never reads the same for two friends. Accents in separate pieces are put together. No name is translated.
- In the lobby, Down goes to "Empezar viaje".

## Impact
- Specs: `ui-shell`, `coop-networking`, `art-pass`, `crossing`.
- Code: `crew_looks.gd`, `coop_session.gd`, `game_shell.gd`, `game_settings.gd`, the lobby, "Tu pinta", the map and its phone copy, the name tag, the crew list, the pointers, the crab, `crossing.gd`. New: `hard_to_see.gd`, `short_names.gd`. The picture `chart_mate.png` goes.
- `settings.cfg` gains a section `[crew]`: the number of each friend's game and the place they had, twelve at most, on the host's computer only. Nothing new is sent, the saved trips are as they were, and no difficulty number changes.
- With exactly 1 player, offline, everything is as it was.
