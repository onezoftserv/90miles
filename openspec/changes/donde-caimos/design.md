## Context

What is there today (read at `584c9b20`; the reading is in the project files, `v2-specs/facts/i1`, `i2` and `i3`):

- Which ending plays is worked out by each peer (`EndingScene.pick`), and so are its pages (`EndingScene.pages`): a dialogue file whose lines may be slots that companions, the vessel or a loss fill. An unfilled slot adds no page. A page is a text: who speaks is never shown.
- The scene is written over one picture (`EndingPicture.build`), made from a data file found by the ending's name. People who are not in the party can stand in it with only a look file (`hosts`).
- About thirty lines, of the endings and of nine people, say sand, beach, pier or gas station.
- Some twenty tests pin how many pages an ending has, or what page 1 or 3 says.
- Landing sends nothing of its own: a client ends its run when the last crossing's result reaches it. Run flags go out at once, on the same ordered channel, and whole to a joiner.
- *Todos* and *El Niño* are drawn at the waterline as you arrive; *Los que llegamos* on a pier in the morning and *Solo* at a pay phone at dusk, some time after.
- There is no lawn, sidewalk or dock among the 18 grounds. A picture can lay one painted piece flat over the ground instead, as the cutter's deck does.
- `Perfil` keeps lifetime counts by key, and two windows merge them.

## Goals / Non-Goals

**Goals:** the second time in a place, something else happens there; the joke is the place's; nothing the endings say today is lost or turns false; the same for one and for four; ready for the lights of `tres-luces`.

**Non-Goals:** walking ashore; choosing the place (next change); places in *Devuelto* or on the storm key; the other four places of the plan; a place that says something about who came.

## Decisions

- **D1. The shore first.** The plan put the place before everything, and that made some thirty lines false: nobody walks up a beach on a golf course. The other way round nothing has to change. You always touch sand, you walk up, and what is behind it is somebody else's morning. The whole change adds pages and rewrites none, and the twenty tests that pin the endings stay as they are. Where exactly is one spot for each ending, chosen so that a man in a golf cart never comes in between a loss and what is said of it, nor between a kid and his call: after the piling's line ("la otra cola: la de los papeles") in the two that arrive on a beach, before the pier in *Los que llegamos*, before the telephone in *Solo*.
- **D2. One change of picture, and which goes first depends on what the ending's picture is.** The beach of *Todos* is the arrival, so it goes first and the scene ends in the place. The pay phone of *Solo* is that evening, so the place goes first; and since it would show the grass while the text still walks on wet sand, those first pages are read in the dark and the place comes up with its own words. A field of the picture's own data says which (`arrives`). Going to the place and coming back would be two cuts in forty seconds.
- **D3. All four at first light.** The last crossing is at night and no page of a place names an hour, so one tint serves the four and needs no rule.
- **D4. The place by the number, the scene by what you have seen.** The daily gives everybody the same place, a guest needs nothing sent but the host's flag, and nobody is told "you know this one" by somebody else's book. Three are dealt though only the middle one is used here, so that `tres-luces` does not move it. The scene could be dealt too, and then a place that comes again would repeat itself half of the time; the count that is kept anyway says which one is due, and it travels in the flag because each profile counts its own.
- **D5. A flag, set before the result.** At `journey_landed` it would be too late for the clients. The first crossing to touch land decides, because the flag is there already for the second: no rule for a party on two rafts beyond "not twice". A raft that arrives with nobody alive decides nothing: nobody landed.
- **D6. No ending.** As a `DataEnums.Ending` a place would move "1 of 6", the music, the album and every test of the endings. It is two data files and a name in a list.
- **D7. No line about who came.** Three pages must be true for one player who lost four friends and for four who lost nobody, whole raft or none. So they say nothing of the raft, of numbers or of the missing, and the loss keeps its own page and its chairs after or before, untouched. That is also why the pictures have no chair: *Los que llegamos* has them in the second.
- **D8. Two scenes a place.** With four places, six players in ten see one twice by their third landing. The second scene costs two texts a place. More places come in a later part.
- **D9. The fisherman has no place of his own.** He is from Miami and the marina asked for it, but it was a rule with no line to explain it, one place out of four would come from a tow and three from the number, and with the lights of `tres-luces` it would have been the exception to every sentence. Towed in, you land where the number says.
- **D10. Kept as a count.** `landed_at_<id>` needs no new field, and two windows already merge counts. On "Finales" it is one line, because eight buttons do not fit on the panel, and less on a phone; it takes its rows from the room that the list of trips has (`RecuerdosScreen.log_rows`), which since `ultima-vuelta` shows up to seven and leaves out the oldest that do not fit.
- **D11. Not among what a number brings.** The base (`quien-es-el-ultimo`) gives a number a point for each thing not seen for a while. Places are only seen by whoever lands, so for somebody who never does they would always be due and always be the same three points.
- **D12. Four, and these four.** Lawn, dock, street and sand: four grounds that cannot be confused in a thumbnail. And they answer each other: one wants four dollars a foot, one will not take the money, one has fresh water to throw on the grass and one has ice for the dog. The hotel's pool comes with the other four.
- **D13. What was left out:** a dance floor of a fifteenth birthday, aerobics and a film shoot (the plan's other four, a later part); the raft tied to a parking meter (it stays on the beach, and may be in pieces); names of real places.

## References

- **Shattered Pixel Dungeon** (`scenes/SurfaceScene.java`): the surface after a win is one drawn scene, by day or by night with the player's own clock, with whoever came along (a pet, an ally by its level) and one grave if there was a loss. Borrowed: whoever came is drawn in it, and it is not the same every time. Rejected: the real clock, which would give two friends two pictures.
- **Brogue CE** (`RogueMain.c`, `victory`): one line, then what everything in the pack is worth, then the feats. Rejected: here nobody asks what you carry, except at the marina.
- **DCSS** (`end.cc`, `end_game`): a win is a line in the scores and a file with the whole story. The libreta is that file already.
- **Don't Starve Together** has no landing: a world goes on, or a fresh one is made when everybody dies (our `docs/REFERENCE_DST.md`, the notes on Survival and Endless). Nothing to take.
- **D14. How it looks is drawn already.** `docs/v2/art/donde-caimos-*.md` have the four pictures, with 1, 4 and 9 people, and the files the game takes. What matters most in them: whoever leans, bends or argues is a still in the sheet, because no pose does that, so only the man of the cart and the man with the clipboard are looks; the ground is quieter than the people (one green in soft bands, a sidewalk a step darker) and the light of the coffee window is a piece apart; one tint for the four, `Color(0.86, 0.80, 0.92)`; and no line of anybody hangs over a head: all of it is on the caption, which starts at y 116 at the earliest.

## Risks / Trade-offs

- **Three more pages for whoever wants to be out.** Between 21 and 28 seconds at the card's own reading time, or three presses, on a screen seen once a landing; alone it nearly doubles the ending, and the call home comes that much later. Whoever plays it by hand judges it with that number. If it drags, the first page goes into the picture and the scene keeps two.
- **The later lines over the place's picture.** After the place, *Todos* and *El Niño* still have Rodríguez's star, the credits and the last joke. None of them stands anywhere, so any picture will do; the captures of 4.4 look at them.
- **Four sheets are most of the lines.** They are drawn once and none of the endings' has to be redrawn.
