> v2. Not to be built before `veintiseis-palmas`, whose hotel this is by day (`docs/v2/new-content.md`, "After the six"). Second of the hotel's three changes; `doblando-turno` stands on it. Needs `otros-cuatro-sitios` for one page of an ending. Written on 2026-12-23 against main at `41de7f16`; check the file names again before starting.

## Why

`veintiseis-palmas` brings the hotel by night, where one hides from a man with a lantern. By day the joke of the place begins: hiding is what gives you away. Whoever walks slowly with a towel on the shoulder and a paper wristband is a guest, and whoever runs, crouches or crosses the beach with two planks and a machete is somebody with a plan. No other island turns a rule of the game round, and by the second island everybody has learned the rule.

It also gives a party something to do with the five minutes that an island without a patrol leaves over.

## What Changes

- **The chambermaid hands out day passes**: a paper wristband that she puts on you herself, good from six to six, one less than there are of you and never less than one. By night she tells you where to sleep until the buffet opens.
- **With it on you pass for a guest while nothing shows.** Five things show: running, crouching, what you have in your hand, what you carry, and working on the raft. The meters' window says which, before anybody sees it.
- **A towel over the shoulder** hides one big thing, one at a time. There is one on every lounge chair.
- **A lifeguard watches the beach** from six to six, and whistles at whoever does not behave like a guest, guest or not. He never asks who you are. If you do not put it right in six seconds he calls Evelio, and Evelio you know.
- **Evelio greets** whoever passes, and names what shows when something does.
- **Number seven can be signed out**: with a wristband, whatever you carry, the man of the boats has you write your name, and gives you a life vest. Floating is optional.
- **The buffet** gives guests a plate each time they ask, and by the third plate, or if you clear your own, the cook knows where you are from. She is on your side, and gives you something for the road.
- **A lounge chair to lie on**, for whoever wears the wristband: nobody asks anything of somebody asleep on a lounge chair.
- **Doreen**, a Canadian, has been saving her chair since yesterday. She knows Gary, who went on an excursion, and his towel has arrived: take it to him on the mangrove.
- **Solo** one wristband is enough and there always is one. **With friends** there is one less than of you; it can be lent, and whoever has none hides, or has the beach, where nobody asks for it.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `npcs-dialogue`: ADDED "What shows", "The day passes", "The lifeguard", "The buffet", "Doreen", "Gary's towel", "The other guests"; MODIFIED "Called by the guard", "Walked to the stop", "The chambermaid", "The man of the pedal boats" (all as `veintiseis-palmas` leaves them).
- `crafting-inventory`: ADDED "The hotel's towel", "Bread with something".
- `escape-routes`: MODIFIED "Number seven" (it can be signed out).
- `survival-meters`: ADDED "A lounge chair to lie on".
- `island-generation`: MODIFIED "The hotel" (the towels, the lifeguard's chair, the buffet).
- `ui-shell`: ADDED "Guest, or what shows"; MODIFIED "The goal row at the hotel", "Whom he means".
- `coop-networking`: MODIFIED "The hotel on every peer".
- `endings-progression`: ADDED "The wristband at another hotel"; MODIFIED "The hotel on the last page".
- `libreta`: MODIFIED "The hotel in the libreta".
- `audio`: ADDED "The hotel by day is heard".
- `art-pass`: ADDED "The hotel by day in pictures".

## Impact

- New: `scripts/world/hotel_guest.gd` (pure: what shows on a body), `hotel_eyes.gd` (the lifeguard's chair, his hours and what he minds), `hotel_buffet.gd`, `resources/items/pulsera.tres`, `toalla.tres`, `pan_con_algo.tres`, `resources/npcs/doreen.tres`, `yordan.tres` and `migdalia.tres` (the last two with name and voice and no spawn rule), `resources/dialogue/doreen_talk.tres`, `resources/pois/bufe.tres`, `silla_salvavidas.tres` and `tumbona.tres`, some 15 drawings.
- Changed: `hotel_keeper.gd`, `hotel_view.gd`, `hotel_tuning.*`, `hotel.tres`, the chambermaid's talk, `coast_cay_veintiseis_palmas.tres` (seven towels, three places), `scripts/data/item_data.gd` (`EquipSlot.WRIST`, at the end), `npc_spawn_rule_data.gd` and `scripts/npc/npc_placement.gd` (somebody who lies on her own place), `scripts/world/rest_keeper.gd` (the lounge chair), `scripts/crafting/effect_applier.gd` (to dry somebody), `scenes/art/player_look.gd` and its parts (wristband, towel), `scenes/ui/meters_hud.gd` (a row), `resources/npcs/turista.tres`, `resources/dialogue/turista_talk.tres`, `turista_libreta.tres`, `yamile_talk.tres` and `scripts/npc/npc_keeper.gd` (Gary, and who waits for his towel), `resources/run_save_tuning.tres`, `scripts/run/epilogue.gd` or whatever plays the place's pages, `resources/hud_text.tres`, `tests/helpers/run_bot.gd`.
- Documents: `docs/ISLANDS.md`, `docs/CHARACTERS.md`, `docs/ITEMS.md`, `docs/GAME_DESIGN.md`, `docs/CONTENT_MANIFEST.md`.
- About 2,500 lines: 980 of code, 500 of data and words, 920 of tests, 100 of documents. In two pull requests: what shows, the wristband, the towel and the chair, the lifeguard, the guard by day and number seven (1,600), then the buffet, the guests, Gary and the last pages (900).
- It deals nothing new by a run's number: the hotel's things are the same in every hotel. The version of the series stays.
