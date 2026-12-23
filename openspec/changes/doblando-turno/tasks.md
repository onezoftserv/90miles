Two pull requests (design D20): sections 1 to 4, then sections 5 to 7. The hotel is whole after each.

# One of the staff

## 1. The cap

- [ ] 1.1 `gorra_del_hotel.tres` (HEAD, 0.2, `HEAT_GAIN` × 0.85, `trade_value = -1`, because 0 would take what any wearable is worth, 3; no `drops_in_weather_ids`), its picture on every head, look and outfit, drawn already (`docs/v2/art/hotel-turno.md`): the thirteen `hair_*_gorra` with their `LookPart`, the icon and the row's 7×7 picture as they are, their ids in the list of `test_look_parts.gd` and the folder's `License.txt`. `LookComposer` takes `hair_<head>_gorra` for `hair_<head>` while the cap is on, on every peer.
- [ ] 1.2 The rack in the lobby, (33,21), with the caps that are left as a second picture over it: one cap for every two who land, one press to whoever has none on them; a cap goes back when its wearer is walked out or leaves the game, or when it has lain about for 20 s; the black screen's words for the first time.
- [ ] 1.3 `HotelGuest`: guest, staff or neither; what shows on staff. The guard, the lifeguard and the row read it. The greetings by day and by night, the calls to a cap (the guard's and the lifeguard's, the second and the third included), the cook's and the man's words; the chambermaid's: the caps in her first talk, the buffet in the next, and to a cap.
- [ ] 1.4 The row in the meters' window with the cap and "De turno"; the notice of the first cap; the player's own lines of `lines.md`, section 1.
- [ ] 1.5 Import, smoke and GUT pass.

## 2. What they ask for

- [ ] 2.1 `HotelErrandData` and the six files (design D5); the validator refuses one with no place, no words or no time.
- [ ] 2.2 `HotelErrands` on the host: who asks, whom (24 tiles by day, his sight by night, 6 s after a greeting), what is next (the first of a stay from a stage of its own in `IslandSeeds.rng_for`, apart from the show's) and what is passed over, one a player and one of each kind at a time, the 40 s and the 40 s, which are the player's and run on with the cap off, the tips, the stories by profile; in the hotel's state to every peer, moved with a player who comes back, a run taken up again has no errand.
- [ ] 2.3 The tray and the glass that melts, the towels, Doreen's rings and what she says at each, the tap, the light and the clothesline. The tray and the cup are a state of the hotel's own and not `heavy_hands`, which never runs: no item, no other hold, one's own speed; lost when their holder dives, falls, is walked out, disappears or takes the cap off. One sprite with the body's own cell over it, under it from behind; the gestures `bandeja`, `apura` and `taza` by that state; lower in the crouch, and the tray afloat before the chest in the water, as the page's table "What the hands do" says. The ring is a `Sprite2D` of that player's own peer in the world's canvas at z -8 (over `DecorView`'s -9 and the pool's -24, under every shadow at -1), with an unshaded material; it is only there from eight to six, so the night never falls on it.
- [ ] 2.4 The mark at the place it goes to, on the frame of the view too, by the rules of the teammate pointers, for that player alone, undimmed by the night, at the page's heights for each place; the row of the errand with its bar, as the page's table has it.
- [ ] 2.5 The coffee: once a stay, spilled by running, hit or put down; nobody asks meanwhile; its own press on him, also while he calls; until six; the lifeguard calls in vain.
- [ ] 2.6 The sounds of "The shift is heard" but for the megaphone, the drum roll and the puff; none has written words, and each goes on the list `UNWRITTEN` of `test_sonidos_por_escrito.gd`.
- [ ] 2.7 The pictures of the first, drawn already (begin at `docs/v2/art/hotel.md`, which has what the three changes of the hotel share: places, heights of words and prompts, lights, folders; the sheets are in `docs/v2/art/hotel-turno.md`): the rack and its caps, the towel that hangs on the line (`docs/v2/art/hotel-playa.md`), the tray, the cup, the spilled coffee, the ring, the mark, the guard with a cup, and Doreen while she waits for her picture (the last cell of `hotel_doreen.png`, `docs/v2/art/hotel-huesped.md`). The sheets, the four gestures of `gestures_hotel_turno.txt` that anybody makes and the page's tool rows as they are, `loose` included; its frames, places, shadows and seconds too, and its list "What the code has to give". Whoever is painted whole goes to `game/assets/art/characters/hotel/` and what is carried or worn to `game/assets/art/finds/`, the two folders `veintiseis-palmas` opens (its task 3.1), each named in their `License.txt`.
- [ ] 2.8 Import, smoke and GUT pass.

## 3. Six boats

- [ ] 3.1 The hold of 3 s with the cap on while the man of the boats is there (the cap wins over the wristband; a count ends if he goes, somebody talks to him or the cap comes off), at the raft or at the board; `hotel:balsa` and `hotel:contada`, both kept; the goal row; his words afterwards.
- [ ] 3.2 The libreta's lines (the count, the shift) and the last page's review, with the errands each player did, in the hotel's state; the party's sum sets the flag `hotel:turno`, kept, at the third.
- [ ] 3.3 The cap at the hotel pool of `otros-cuatro-sitios`, before the wristband's page; the line at the abandoned resort.
- [ ] 3.4 Import, smoke and GUT pass.

## 4. Tests, measure and documents of the first

- [ ] 4.1 `test_doblando_turno.gd`: what shows on staff, cap over wristband, each errand done, late, melted and dropped, with the cap off and on again, no towel left, the order from the number, the tips, the stories, 40 and 40, six and eight o'clock in the middle of one; a cap called twice and three times.
- [ ] 4.2 `test_doblando_turno_solo.gd`, exactly 1 player, offline, through the shell with the hotel pinned: the rack by night, past the guard with eight poles, crouching in front of him, an errand of his and an errand not done, walked out in a cap, the picture into the pool, coffee spilled and coffee given, past the lifeguard with a load after it, six boats, a count cut short by his lunch and by the cap coming off; a cap 20 s on the ground; the libreta's line for the count and for the shift, the staff's review, the resort and the other hotel's pool with the cap on.
- [ ] 4.3 `test_doblando_turno_net.gd`: three peers, two caps and two different errands; a client who runs with ice with 150 ms of delay; coffee given by a client; a cap that changes heads in the middle of an errand; a wearer who leaves the game, with the cap back on the rack; a joiner.
- [ ] 4.4 `test_doblando_turno_guardada.gd`: put down with the cap on, with an errand, with the raft counted out, after the coffee: the stay begins anew and the flags stay.
- [ ] 4.5 The readers of texts, `test_hud_text`, `test_la_habladera`, and the check that no line of the hotel says whether the player is a man or a woman, with the new lines.
- [ ] 4.6 The run bot with `--gorra`; 40 numbers of the careful one alone and of the novice alone with the hotel pinned, against the hotel without it: landed, seconds on the island, seconds in errands. The table goes in the pull request and to the Duet chat, with the numbers of design D22.
- [ ] 4.7 Captures: the cap on each body, the tray, the rings, the row with each word, the black screen; in both languages and both sizes of letters, looked at one by one beside the boards of `docs/v2/art/hotel-turno.md`.
- [ ] 4.8 `docs/ITEMS.md`, `docs/CHARACTERS.md`, `docs/ISLANDS.md`, `docs/GAME_DESIGN.md`, `docs/CONTENT_MANIFEST.md`, `tasks/doblando-turno.md`.
- [ ] 4.9 Import twice, smoke, GUT, the Python tool suites, `openspec validate`.

# The show and the game

## 5. Three shows

- [ ] 5.1 `HotelShows` (pure): which of the three from the run's number, with dice of its own; number 0 has the trio; who stands where at any second. `HotelShows.pin(id)`: `tests/hooks/pre_run.gd` pins the trio for every test that asks for no show, and the bot takes `--show=`. The trio's words as they are, and the visitor with the maracas or the conch horn. The chambermaid's words for each show.
- [ ] 5.2 The magician: his hours, his 10 s, the press, the volunteer drawn at his left hand until 0.24 s, the puff, the 4 s of black (the overlay of "Walked to the stop", with its own line), the umbrella by the boats, the rope once a stay, the 4 Ánimo once, to whoever went up too; the guard calls nobody for those seconds; the libreta's line, before the others; his words in the singer's place.
- [ ] 5.3 The conga: `HotelRound` with ten and eleven on those nights, only from the corner; eight sprites with no body, placed by the clock and his round alone on the cells the guard has left, bending with them, by the page's rule (`conga_at`, `everybody_at`, `holds_on` and `guard_at` of its painter), down from the stage before he sets off and home after; the gesture `conga` for a player in it with empty hands; whoever is within 1.5 tiles of it, or within 4 of the end of the road while it dances there; back up without him when he walks somebody out; the Ánimo; midnight wherever they are.
- [ ] 5.4 The megaphone, the drum roll, the puff, the cowbell and the voices that move with the line, of the repository's own generator, and the written words of the megaphone, the puff and the cowbell.
- [ ] 5.5 The pictures of the shows, drawn already (`docs/v2/art/hotel-turno.md`): El Gran Pepín, his smoke and his rope (`soga_panuelos`, for the notice and the ground: in the bag it is a `rope`), the conga from the front, the back and both sides, with the page's rows, frames and seconds as they are.
- [ ] 5.6 Import, smoke and GUT pass.

## 6. The pool game

- [ ] 6.1 `HotelPoolGame` (pure): the calls from the number and the hour, and whether a body does what was called, with its second. The host's keeper: who is in, out, gone or has won; the prize.
- [ ] 6.2 Yusimí on the stage, her figure, her megaphone ten seconds before, her words, the player's answer; the call at the foot of the screen, over the item bar, with its three small bodies; the sheets, rows, seconds and the window's place of `docs/v2/art/hotel-turno.md` as they are; the notice of the first game.
- [ ] 6.3 What shows after leaving halfway, that nothing else does on whoever is in it, and that whoever was only passing is not.
- [ ] 6.4 Import, smoke and GUT pass.

## 7. Tests, measure and documents of the second

- [ ] 7.1 `test_los_tres_shows.gd`: 3,000 numbers; every cell of the conga for a whole night against the guard's; nothing of any other island moved by the new dice.
- [ ] 7.2 `test_el_mago_y_la_conga_solo.gd`, exactly 1 player, offline: gone, gone again, nobody goes up; landing during a conga, eight poles in it, the hook undone in it, ahead of it, eleven o'clock with him by the boats, midnight in it; the maracas with and without the Músico, the conch horn; disappeared and then walked out, with the magician's line alone in the libreta.
- [ ] 7.3 `test_el_juego_de_la_piscina.gd`: alone and as four, each call just in time and just late, only passing, left halfway, out and gone, won twice in a stay, at eleven with a cap on; `test_doblando_turno_net.gd` with a client in the game and a volunteer who drops during the black.
- [ ] 7.4 The frame time with the conga, four players and the lantern on the slowest device of `docs/PLAYTEST.md`; the smoke with reduced flashes.
- [ ] 7.5 Captures: each show by night, the conga round the corner, the game with each call, in both languages and both sizes of letters, looked at one by one beside the page's boards.
- [ ] 7.6 The version of the series goes up by one, and its card is dealt again.
- [ ] 7.7 The run bot, 40 numbers of the novice and of the careful one alone with the hotel pinned, with each of the three shows: landed, seconds on the island, times called. To the Duet chat.
- [ ] 7.8 The documents again, `docs/v2/new-content.md` (built), `tasks/doblando-turno-shows.md`.
- [ ] 7.9 Import twice, smoke, GUT, the Python tool suites, `openspec validate`.
