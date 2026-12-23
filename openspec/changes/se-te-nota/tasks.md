Two pull requests (design D15): sections 1 to 4, then sections 5 to 7. The hotel is whole after each.

# Passing for a guest

## 1. What shows

- [ ] 1.1 `HotelGuest` in `scripts/world/hotel_guest.gd` (pure): from a body, its bag and the hour, whether it passes, and which of the five things shows, in the order of "What shows"; the seconds of running and crouching are counted on the host by the keeper's step, not by frames or intents; what is in the hand is `PlayerBody.held_slot`'s item with `weapon_class` BLADE or SPEAR, and a tied sack or a closed cooler is opened up and counted. Numbers in `HotelTuning`.
- [ ] 1.2 `EquipSlot.WRIST` at the end of its enum, and every place that names it (`inventory.gd`, `item_card_text.gd`, `item_user.gd`, `oficio.gd`, and the lists of worn places in `test_gear_items.gd` and `test_equipment.gd`); `resources/items/pulsera.tres` (`trade_value = -1`, because 0 would take what any wearable is worth, 3) and `toalla.tres` (worth 1) with two uses in this order: to dry (conditions: soaked, and no squall; `CURE_STATUS` of `SOAKED` calls `set_wetness(0)` in `EffectApplier`, because today it clears the flag and the wetness puts it back on the next step), then to wear.
- [ ] 1.3 The wristband on the wrist and the towel over the shoulder on every body, pose and outfit, seen by every peer: the parts `item_pulsera` and the four `item_toalla`, in `characters/parts/`, laid by `LookComposer` over the finished look, the towel first; which of the four, by what is under it; the wristband in the gestures. All of it as `docs/v2/art/hotel-huesped.md` has it.
- [ ] 1.4 The row in the meters' window: the wristband, its bar until six and its grey hours, the five words with the open eye. In both languages and both sizes of letters. The notice of the first time, in place of the other.
- [ ] 1.5 Import, smoke and GUT pass.

## 2. Who looks

- [ ] 2.1 `HotelKeeper`: a wristband that is good stops the guard's call; what shows brings his call by its name, and passing for a guest ends it; one call from the first to the last whatever shows meanwhile; never under 3 s for the first three; a greeting once a day a player, the welcome after a walk to the stop, and six o'clock.
- [ ] 2.2 `HotelEyes`: the lifeguard on his chair by the clock, his sight, his whistle, his seconds, and Evelio, who comes for whoever he calls and is gone from his round. One call a player at a time, whoever's it is, with one count of calls for the two. His 8 tiles are not the guard's. A big thing taken up during a call for the load ends its seconds. Nobody comes, and he whistles at nobody, while Evelio is walking somebody out or coming back to his booth.
- [ ] 2.3 The seven towels: rows of group `hotel` in the hotel's layout, on the cells of the lounge chairs, with the bare chair as the decor under them; `silla_salvavidas` (10,32) among the places by name. `RestKeeper`: a bare chair for whoever wears a good wristband.
- [ ] 2.4 The chambermaid: the wristbands (one less than landed, at least one, counted at the landing; a run taken up again begins the island anew with the bag of the landing, so they are all with her again), put on the wrist, the line about the buffet by night, and her three lines by day in place of the others.
- [ ] 2.5 Pictures and sounds of the first, from `docs/v2/art` with the rows of its pages (begin with `docs/v2/art/hotel.md`, which says what each change makes and what the pages share): the lifeguard on his chair, climbing down and walking off north by column 11 (`hotel-huesped.md`), the chair empty and the lounge chair with its towel, bare and with somebody on it (`hotel-playa.md`), the icons of the wristband and the towel; `SeeThrough` with a number for how high somebody is, 21 px for him; the whistle, with "Pito" in writing. Whoever is painted whole goes to `game/assets/art/characters/hotel/`, and what is taken and is bigger than an icon to `game/assets/art/finds/`, each written in the `License.txt` of its folder. Both folders, and `finds` in the lists of `tools/art/check.py`, `art_checks.gd` and `test_art_tracked.gd`, are there since `veintiseis-palmas`; if they are not, this change makes them.
- [ ] 2.6 Import, smoke and GUT pass.

## 3. Number seven, signed for

- [ ] 3.1 The hold of 3 s at the raft while the man of the boats is there and the wristband is good, whatever shows; which of the two holds it is, settled as it begins; what ends it; the flag `hotel:balsa` as the hook sets it, and `hotel:firmada` beside it, both in `kept_flags`; his line to whoever has no wristband; the pen; the life vest, one a stay, into the bag or at their feet. The goal row and the prompt.
- [ ] 3.2 The libreta's line and the last page's.
- [ ] 3.3 Import, smoke and GUT pass.

## 4. Tests, measure and documents of the first

- [ ] 4.1 `test_se_te_nota.gd`: each of the five, just under and just over its number; the order; the crawl; one pole under a towel in the selected slot shows nothing; a sack with one pole, and with two; a ball; six looks and all outfits; the wristband at 05:59, 06:00, 17:59 and 18:00; the weights of every item in the game against the rule, listed in the test so that a new one is looked at.
- [ ] 4.2 `test_se_te_nota_solo.gd`, exactly 1 player, offline, through the shell with the hotel pinned: a wristband at four in the morning; past the guard at ten; two poles in front of the lifeguard, put right and not, and a third one; no wristband on the beach and on the paving; asleep on a lounge chair with four planks; number seven signed for with planks in the bag, and Cuco off to lunch in the middle of it; six o'clock in front of Evelio; walked out and welcomed.
- [ ] 4.3 `test_se_te_nota_net.gd`: four and three wristbands, one lent; a client who runs with 150 ms of delay out of everybody's sight (the row alone) and in the guard's (row and call by the host's word, in the same step); two called at once with Evelio on his way back; a joiner by day; both watchers on one player.
- [ ] 4.4 `test_se_te_nota_guardada.gd`: put down with the wristband on (taken up again it is not in the bag, and she has one to give), with the raft signed for, with a towel (which is back on its chair).
- [ ] 4.5 The readers of texts, `test_hud_text`, `test_la_habladera`, and the check that no line of the hotel says whether the player is a man or a woman, with the new lines.
- [ ] 4.6 The run bot by day (design D16), `--pulsera`; 40 numbers of the careful one alone with the hotel pinned, landing at the hour they land and landing at eight in the morning, against `veintiseis-palmas` alone; the same for four careful ones, on 20 numbers. For every table: in how many runs anybody was still on the island at six in the morning and at nine, and in how many somebody was called for what shows, signed number seven out or ate a plate. The table goes in the pull request and to the Duet chat, with the numbers of design D20.
- [ ] 4.7 Captures: the row with each word, the towel and the wristband on each body, the lifeguard and his whistle; in both languages and both sizes of letters, looked at one by one.
- [ ] 4.8 `docs/ITEMS.md`, `docs/CHARACTERS.md`, `docs/ISLANDS.md`, `docs/GAME_DESIGN.md`, `docs/CONTENT_MANIFEST.md`, `tasks/se-te-nota.md`.
- [ ] 4.9 Import twice, smoke, GUT, the Python tool suites, `openspec validate`.

# The buffet and the guests

## 5. The buffet

- [ ] 5.1 `HotelBuffet`: the counter at (27,17) with Migdalia behind it from six to six, the plate and what it feeds, the table at (25,17), under the same roof, with a plate a player and "Clear your plate" for whose it is; each player's count by day and the secret for the run; `pan_con_algo`, the water pouch for good manners, and the family's bread.
- [ ] 5.2 Pictures and sounds of the buffet: the counter, its five trays and the table with its plates (`docs/v2/art/hotel-casas.md`); Migdalia (`hotel-huesped.md`), two sprites with one frame number, her body behind the counter and her head and hands before it, with 8 px more of the ranchón's roof open round her, and the prompts of the counter and the table 8 px under their point; the bread's icon; the lid and the plate.
- [ ] 5.3 Import, smoke and GUT pass.

## 6. The guests

- [ ] 6.1 Doreen: `doreen.tres` on the hotel only; `on_place`, a new field of `NpcSpawnRuleData`, puts her on the place's own cell, `tumbona` (13,30), where every other rule stands somebody beside it; the island's description, which said that nobody lay on any of the chairs; her talk, Gary's towel once a run, folded on the sand beside her until she gives it (`finds/hotel_toalla_gary.png`), her cells but the last, which is for the picture of `doblando-turno`, and her portrait; an `NpcBody` with no look file, drawn by `HotelView` (`hotel-huesped.md`).
- [ ] 6.2 The four at the pool in `HotelView`, by the clock, and their lines to whoever is within 10 tiles; their four drawings (`hotel-huesped.md`: two in the water, one on a mattress and one in a swimming ring, and two on the rim), and the pool's water and murmur by day.
- [ ] 6.3 Gary: the towel before anything else, his sunglasses, the 6 Ánimo, one later line, and the libreta's; his look from then on, `turista_toalla`. The run flag `turista:toalla`, in `kept_flags`: while it is set these are not drawn: `turista_greet_2`, the state `greet_otra_vez_b`, Yamilé's `greet_otra_vez_c`, and the lines of `turista_libreta` that say he waits (`NpcKeeper._after_talk`, which writes the libreta right after the first talk, learns to ask).
- [ ] 6.4 The wristband at the other hotel's pool: a page of `landfall_piscina`'s first scene by what the party landed with, in the host's result, the same on every peer.
- [ ] 6.5 Import, smoke and GUT pass.

## 7. Tests and documents of the second

- [ ] 7.1 `test_el_bufe_solo.gd`, exactly 1 player, offline: three plates; one plate and good manners; the day after; a friend with no wristband; no wristband; closed; under the ranchón nobody calls. Two at the counter in `test_se_te_nota_net.gd`.
- [ ] 7.2 `test_la_toalla_de_gary.gd`: with the towel and without, from Doreen and from a chair, before and after the coconut, in a saved run; nobody waits for a towel afterwards.
- [ ] 7.3 The hotel pool's scene with and without a wristband, first time and second, for one and for four.
- [ ] 7.4 Captures: the counter, the table, Doreen by day and by night, the pool with its guests, Gary with his towel, in both languages, looked at one by one; every face at the game's size and enlarged, by the rule of `art-pass`.
- [ ] 7.5 The documents again, `docs/v2/new-content.md` (built), `tasks/se-te-nota-bufe.md`.
- [ ] 7.6 Import twice, smoke, GUT, the Python tool suites, `openspec validate`.
