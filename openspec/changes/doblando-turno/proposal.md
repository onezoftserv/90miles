> v2. Not to be built before `se-te-nota`, whose wristband this is the other side of (`docs/v2/new-content.md`, "After the six"). Third and last of the hotel's three changes. Written on 2026-12-23 against main at `41de7f16`; check the file names again before starting.

## Why

`veintiseis-palmas` is the hotel where one hides, and `se-te-nota` the one where one pretends to be a guest: comfortable, slow, one thing at a time, until six. This is the third way of being there, and the one that tells the joke whole: put a cap on that says STAFF and nobody looks at you again. You may run, carry eight poles and swing a machete at noon in front of everybody. They only want things.

It also gives the hotel its variety. A player who lands there for the third time has seen the lantern, the wristband and the song; what is different from one hotel to the next is which show there is, and as whom one goes this time.

## What Changes

- **Caps hang on a rack in the lobby**, one for every two who land, and the chambermaid says so in her first talk. With one on you are staff, at any hour, day and night. Everything that gives a guest away is what working looks like.
- **The price is that they ask you for things**: by day the guests, for ice that lasts a quarter of an hour, a towel, and a picture in which everything has to fit, and they call as far as the raft; by night Evelio, for a tap that he hears in his knee. If you leave them waiting, it shows.
- **They pay** in tips, four a stay, and Evelio in stories.
- **The guard goes without coffee.** The cook has a drop put away for him. If it reaches him without being spilled, he sees nobody until the next morning.
- **Number seven has a third door**: the man of the boats has seven on his list; you count them, there are six.
- **Three shows**, one a hotel: the trio, which knows a colleague when it hears one; a magician who makes people disappear and has never got one back; and a conga that goes behind the guard's lantern down to the boats and back.
- **Yusimí's game by the pool**, at eleven and at four: walk, statue, down. She compliments you on your Spanish. Whoever leaves halfway stands out; whoever stays may win, and nobody is more surprised than she is.
- **Solo**, one person is all three in one day: yourself, guest and staff. **With friends**, somebody works.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `npcs-dialogue`: ADDED "On the staff", "Errands", "Coffee for the guard", "The pool game", "The magician", "The conga"; MODIFIED "What shows", "Called by the guard", "The guard's round", "The lifeguard", "Walked to the stop", "The day passes", "The chambermaid", "Doreen", "The man of the pedal boats", "The buffet", "The other guests", "What goes back to the hotel", "The show" (all as `veintiseis-palmas` and `se-te-nota` leave them).
- `crafting-inventory`: ADDED "The hotel's cap".
- `escape-routes`: MODIFIED "Number seven" (it can be counted out).
- `ui-shell`: ADDED "Where the errand is"; MODIFIED "Guest, or what shows", "The goal row at the hotel".
- `coop-networking`: MODIFIED "The hotel on every peer".
- `endings-progression`: ADDED "The cap at another hotel"; MODIFIED "The wristband at another hotel", "The hotel on the last page".
- `libreta`: MODIFIED "The hotel in the libreta".
- `audio`: ADDED "The shift is heard"; MODIFIED "The hotel is heard".
- `art-pass`: ADDED "The shift in pictures".

## Impact

- New: `scripts/data/hotel_errand_data.gd` and six files in `resources/hotel_errands/`, `scripts/world/hotel_errands.gd` (who asks whom for what, and until when: the host's), `hotel_pool_game.gd` (the calls from the number and the hour, and whether a body does what was called: pure), `hotel_shows.gd` (which show, and where everybody of it is: pure), `resources/items/gorra_del_hotel.tres`, `resources/npcs/yusimi.tres` and `pepin.tres` (name and voice, no spawn rule), their drawings, which are done (`docs/v2/art/hotel-turno.md`): thirteen sheets, two icons, a picture for the row and the cap on thirteen heads.
- Changed: `hotel_keeper.gd`, `hotel_view.gd`, `hotel_guest.gd`, `hotel_round.gd` (ten and eleven, on a night of conga), `hotel_buffet.gd`, `hotel_tuning.*`, `hotel.tres`, the talks of the chambermaid and Doreen, `scenes/ui/meters_hud.gd` (the row), `resources/run_save_tuning.tres` (two flags that are kept), `tests/hooks/pre_run.gd`, `test_sonidos_por_escrito.gd` (the sounds without words), the page of the hotel pool's scene, `resources/dialogue/voz_propia.tres`, `tests/helpers/run_bot.gd`.
- Documents: `docs/ISLANDS.md`, `docs/CHARACTERS.md`, `docs/ITEMS.md`, `docs/GAME_DESIGN.md`, `docs/CONTENT_MANIFEST.md`.
- About 2,700 lines: 1,100 of code, 500 of data and words, 1,000 of tests, 100 of documents. In two pull requests: the cap, the errands, the coffee and the count (1,500), then the three shows and the pool game (1,200).
- **It moves what a number deals**: two hotels in three have another show than before. It raises the seed's version ("the series", change `la-serie`), once, with the second pull request.
