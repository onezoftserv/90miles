# Design: Ya tienes expediente

## Context

Read against main at `7106203d` on 2026-12-23; the facts with files and lines are in `/mnt/project-files/v2-specs/medidas/facts/law.md`, section 2, and the try of the rule in `v2-specs/medidas/tries/expediente.md`.

- **The plane** (`scripts/world/avioneta_keeper.gd`): one stay in five from island 3, once a run by the flag `avioneta_vino`, by day, heard 18 s before it is overhead (8 s held and 10 s of flight), two looks of 7 tiles. Seen: `avioneta_aviso`, a box, and the American cutter on the next crossing.
- **The drone** (`scripts/world/drone_keeper.gd`): one stay in ten of the far and final bands, at any hour. It harms nobody; a wave brings the Miami fisherman to the last crossing.
- **The American cutter** has the Cuban one's numbers. **Whoever is tied down is never seen** (`CrossingCutter.shows`), and `CutterPass.placed` takes everything but the squall out of its 29 seconds: leaving island 4 a crossing goes from 7.5 rocks to 5.4 and from 5.3 pieces of driftwood to 3.3. A report is a present to whoever has a rope.
- **The plan's rule, tried as written** (plane in every stay, no box, a drone that reports): 24 sightings, 13 crossings with the cutter, nobody caught; 7 landed against 8, and six of the ten trips ended in the same second as today.
- `avioneta_aviso` is not among the flags kept with a run (`run_save_tuning.tres:9`): leaving and going on wipes a sighting.
- Ten companions have a line on `avioneta_aviso`, and it speaks of the box.

## Goals / Non-Goals

**Goals:** two things in the sky one listens for on every island; a price one pays later and knows beforehand; a sea that is worse with them in it and not better; a photo everybody at the table wants to hear described.

**Non-Goals:** a plane that shoots; soldiers who land because of a photo; anything on the last crossing, which has its own cutter; a file one can steal or burn.

## Decisions

- **D1. A photo is a cutter.** One count, said in four places: when it is taken, under the launch prompt, as the crossing opens and as they come. What brings what is never a riddle.
- **D2. The first one is the ID card's, and the drone comes to island 2.** Without them the medida starts on island 3, some twenty minutes in, and a medida has to be met early (`las-medidas` D1). Forty of the careful bot's 43 stays on island 2 began by night, so the first caption comes at about minute eleven. A drawn island has no chain, so there the piece is matched by the island's own family (`SetPieceSites.fits_family`), as the signal fire's is. The card's is the Cuban cutter's because the card is from there: the hull, the lines and the capture are the ones every trip meets on its second crossing.
- **D3. The sea is not cleared, and a cutter pushes a log.** `CutterPass` puts rocks, sharks and swells back outside the window, as `EstrechoPass` already does with its sharks: at the nearest free time, or else in the place of a piece one can pick up. Those kill, and a tied rider cannot dodge. Driftwood stays, and each cutter sends one piece more down the raft's own line. Without that, tying down was a one-second hold that cost nothing against one cutter or two: the best play was to ignore the sky, pose and tie. Now the rope hides and does not steer (5 of integrity and a leak a piece), the paddle dodges and does not hide from two, and with one photo there is a choice. Of the whole medida this is the piece that turns a sighting from a present into a price.
- **D4. Two at once and not one after the other.** Two in a row are the same 29 seconds twice, with nothing new to do. From both sides at once there is no dark side, so the half of the players who answer by paddling (and are right to, today) have to learn the rope, and a friend left loose at the paddle is everybody's problem.
- **D5. One for each camera, so two at the most,** and only where one can tie down. A board has no mast: with two it would have no answer at all. A second photo by the same camera adds none: the file is three yes-or-nos, and four careless friends pay no more than one. **Never one of each country:** one photo and a report of the launch of six o'clock would be a Cuban cutter and an American one, with no line that fits both and two captures that differ. The American takes the other's place, as today.
- **D6. The plane looks once, wider.** Two looks of seven tiles over an island are a lottery of where it passes; one of eleven, heard some 17 seconds before it can see anybody, is a question with an answer: am I under something, and is my fire out?
- **D7. The drone by night, on the middle islands too.** The plane is of the day. With the drone of the far band alone, at any hour, most trips meet it once, and eight of its eleven sightings were on the last bar, where the next crossing is the last one and nobody comes. By night it finds people by their fire, which is where they are.
  It turns once and not one and a half times (12 s of circle and not 18, a value held over its file): the try showed that what hiding costs is the time under a tree, and that whoever ignored the sky and paid at sea did better. The price at sea cannot go up ("Numbers"), so hiding has to be cheap.
- **D8. Posing.** The wave brought a fisherman who tows a boat across the last stretch: with a drone on every island it would be a tow for all. In its place, a second of vanity that changes nothing but the photo and five points of Ánimo. It is what this medida gives back, and what one does anyway when there is no time to hide.
- **D9. It wakes whoever sleeps in the open.** A photo taken of somebody asleep, at the pace of the night, would be a fine with no warning. Under a roof with the fire out nobody is woken and nobody is seen: a roof is worth looking for. Under one with a fire of theirs near, the fire is the photo, so they are woken too.
- **D10. Its own flags.** `foto_carne`, `foto_avioneta`, `foto_dron`, set by the host and kept with the run. Neither `avioneta_vino`, `avioneta_aviso` nor `pescador_dron` is set, so none of the companions speaks of a box that did not fall, and the fisherman's other three calls (the radio, the buoy's lamp, the contest) stay as they are.
- **D11. What a capture costs is as today,** the Americans' thirty of water and thirty of food included. A harder capture was thought of and left out: it would punish the one who already lost the raft.
- **D12. A heading that sells the plane** (`avioneta` of `mas-letra-chiquita`) keeps its place in the deck and says the truth: a plane, and photos in place of water. There the plane that is sold stands on no other island; here it stands on all, so the plane's keeper asks `SetPieceSites.fits` and never `rolled`. The drone's asks neither: its file says the far and the final band, and with this medida it goes by a list of its own in `expediente_tuning.tres` (island 2, the middle and the far band). Two of El amarillo's three lines about it hold; the one about the food has another (`lines.md`, 5).
- **D13. In code.** `Expediente` (static, over `RunRecord`): `photos(record) -> int`, `add(record, from)`, `spend(record)`, `number(run_seed)`. `CUTTER_PAIR = 8` in `crossing_beat.gd`: a pair is always American, `extra` 12 at sea and 14 kept in port. `is_american()` is `extra & 4`, `is_pair()` is `extra & 8`, `cutter_side()` is `extra & 3`; a pair at sea has no side, and nobody asks it for one. `from_array` takes 0 to 2, 4 to 6, 12 and 14 and refuses the rest: today it answers null for any other, and every guest would throw the whole plan away. The same goes for the mark of a pushed piece, which today's reading refuses (`crossing_beat.gd:146` takes plain driftwood and sargassum). `CrossingCutter.is_lit`, `in_dark` and `dark_lane` read the bit, and so do the look, the sound, the calls and the row at sea; the second hull is another ship of the same yard (`cutter_us_2`), always from the east, on the same clock; her lamp and her siren blink half a beat later. **The pushed piece** is a `DEBRIS` beat with a bit of its own (`DEBRIS_PUSHED`, for its first line and its picture) and another for the side it comes from (with two, the one at 4 s from the west and the one at 7 s from the east), on lane 0 of the host's plan, at 4 s of the sweep and, with two, at 7 s. Lane 0 and not the lane the raft had at the call: with nobody at the paddle the current takes any raft back there in the twelve seconds before the first one comes, so a log aimed at the call's lane would miss whoever paddled aside and tied down.
- **D14. Clashes** with Operativo nacional: two medidas that say "hide" are one medida twice. With Temporada ciclónica: in the rain nobody flies and nobody sails.
- **D15. What counts as a fire.** Today's plane counts every node of the fires' group: also the neighbor's signal fire and scrub that smokes. A cutter for a candela nobody lit would be a joke on the wrong person, and with Ni un fósforo it would be one on every island. So the medida counts a fire that a player laid, and says so when the only one was the neighbor's. With Ni un fósforo that is also the answer: put yours out, and the raft's lamp keeps the flame.
- **D16. Crabs first.** The raid is warned 20 to 60 s after dark and the drone comes 40 to 100 s after it. The raid's row sends everybody to the shallows or to the fire, and in both one is a photo. The drone waits until the crabs have gone home.
- **D17. The bot** gets under something within its reach when it hears either, puts out its fire if there is time, and ties down on a crossing with photos. A novice does neither. `--medidas=expediente`.
- **D18. In fog they are blind, as today.** The beam does not shine, so nobody is seen, and with nothing to see nobody clears the way: no log either. A log nobody can see coming would be a fine and not a price. The photos are spent all the same: they did come, and the fog is the one clerk who ever lost a file in your favor.
- **D19. Who is loose is said with the game's own eyes.** Tied and standing differ by 6 px, and with four aboard, at night, nobody can tell. The open eye and the closed one already mean "seen" and "not seen" ashore, so here they need no words, and for one player they answer whether the knot is done. Only while a light lies on the raft, and only with this medida: in every other run the boat has one light and a dark side, and is as it was.
- **D20. They look for people; they do not shoot at them.** Tried in the game: today's yellow line down the middle of the beam, once from each ship and both ending on the raft, was read as gunfire. With this medida the core of the light is a softer cone inside the other. The crew hold up a photo and, when the two pass, wave to each other.

### Numbers

For the Duet chat (the merge does not wait): the card's photo, one pass of 11 tiles, the drone's one second and island 2, two cutters at the most, one pushed piece for each, twelve seconds of circle.

Tried in a copy of the game with the run bot, alone, run numbers 1 to 20, each against itself without the medida (`v2-specs/medidas/tries/expediente.md`):

| | Landed | Arrests | Photos a run |
| --- | --- | --- | --- |
| Careful, today | 16 of 20 | 2 | |
| Careful, never hides | 15 of 20 | 7 | 2.7 |
| Careful, leaves its work and hides each time, the drone's old circle of 18 s | 9 of 20 | 9 | 1.2 |
| The same, a circle of 12 s | 12 of 20 | 8 | 1.3 |
| Middling, today | 7 of 20 | 7 | |
| Middling, never hides | 5 of 20 | 18 | 2.9 |
| Middling, hides each time, 18 s | 5 of 20 | 10 | 1.2 |
| The same, 12 s | 6 of 20 | 11 | 1.3 |

And what the raft lost on a crossing: careful 19 with no cutter, 26 with one, 44 with two; middling 32, 64 and 43.

Without the pushed piece, and with the sea cleared as today, all ten trips of ten landed: the cutter was a present. With it a photo is a price, and it is as high as it can go, for the middling bot lands five of twenty and is taken aboard nearly once a trip. That is what the 3 is for: whoever does not know it yet meets two cutters with nowhere to paddle. Whoever ties down in time loses one landing of twenty, so it goes on Saturdays.

Hiding came out as the worse play for a careful player, and that is the one thing here to look at again: with the old circle, 25 s each time under a tree, seven minutes more ashore a trip, five of eleven deaths by thirst. A person mends, eats or ties something meanwhile and the bot only waits, so part of it is the bot. The shorter circle is the other part: tried on the same twenty trips it gave back three landings of the six that hiding had cost, for the same photos. A middling player loses nothing by hiding, and is taken aboard about half as often. The honest advice, and what the captions say by counting: let one go, and hide from the second. The first crossing took 1 careful player of 20 and 5 middling ones, some ten minutes each, which is why its opening line says what to do.

## References

- **Shattered Pixel Dungeon** (`AlarmTrap.activate`, `Mob.beckon`): one spot that calls everybody to it. Borrowed: a caller one can see. Rejected: that they come here and now.
- **Brogue CE** (`startLevel` in `RogueMain.c`, `STATUS_ENTERS_LEVEL_IN`: who had you in sight as you took the stairs comes down after you, some turns later): being seen here is paid for on the way out. Borrowed: that.
- **DCSS** (`DUR_SENTINEL_MARK`, `mon-behv.cc`): a mark that hurts nobody and tells everybody where you are. Borrowed: harmless in itself. Rejected: that it wears off; here one spends it.
- **Don't Starve Together** (wiki [Krampus](https://dontstarve.wiki.gg/wiki/Krampus/DST)): deeds are counted, and at a number somebody comes for you, more of them the later in the game. Borrowed: a count that sends for somebody. Rejected: that the count is not shown, and that it goes down by waiting.

## Risks / Trade-offs

- **Whoever always ties down is not caught** by one or by two. That is the answer, and its price is in the wood: a piece for each cutter, with its leak. If the bot shows that it is too little, the pushed pieces go up before anything else (data).
- **A fire at night on every island from the third on is a photo waiting to be taken.** Under a roof there is no need of one; on a reef there is no roof. It is the choice this medida is about.
- **With four, one careless friend is a cutter for all.** That is said to all four with the name of whoever came out, and it is the part they will remember.
