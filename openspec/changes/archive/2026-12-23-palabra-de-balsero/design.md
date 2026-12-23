## Context

The first reading (`dicho-y-hecho` and the four changes that came with it) left the rule used here: the code follows the text when a player would plan on the text; the text follows the code, in both languages, when the code is on purpose. Jokes and figures of speech are left alone.

## Reference games

`reference/` is not cloned on this machine and no page of the Don't Starve Together wiki was read for this change: it designs nothing new. It keeps what the game says in step with what it already does.

## Decisions

1. **A boat in port is away, whatever its clock says.** In a squall the boat's clock stands still, and a clock stopped in the middle of its lap read as "here now". `PatrolForecast.boats_of` leaves out the boats that are away while the weather keeps them in port. A boat docked with its squad ashore stays where it is in a squall, so it still counts.
2. **One question, "can a boat see the sea in this weather?"** (`LaunchSight.blind_in`), asked by the launch and by both notices that tell of the guard's eyes: the party's own lure (`LureWatch`) and someone else's fire (`Humareda`). With the answer no, they say nothing: the squall and the fog have lines of their own.
3. **The box has its own run flag** (`avioneta_caja`), set when it lands. The flag of having been seen is the American cutter's, and the next launch spends it, so the companions who had not spoken yet never got their turn. The box's flag stays.
4. **The bale's talk ends when its owners have been** (`set_piece:the_bale:cerrado`, set as they leave). A second condition on the ten lines, no code.
5. **Staying is no loss, in the scene too.** The summary, the picture of the ending and the spec already said so; `EndingScene.lost_count` was the only one that counted Tomás. The words of *Todos* now speak of losing nobody instead of everybody having come: his wave opens the same scene.
6. **Ramón's boat has a motor.** The sound (`la-balsa-suena`), the drawing of its deck and the other trip he offers all have one, so his two lines and Papo's answer changed, not the boat.
7. **What came out of the water is data** (`PracticaTuning.water_catches`). The snare's hutía is still practice for Pesca; only the nickname's count leaves it out.
8. **The libreta's goal is left as it is.** "Pa' ganarte esta vez" can stand over something this run is past. `algo-que-querer`, written at the same time, calls it "Lo que hay pa' ganar", which is true of this run or a later one, so nothing is filtered here.
9. **The guide and the menu say what the wait decides.** Since `el-que-se-va-primero`, whoever is on their feet and free when the wait ends keeps their part in the run; the captive, the taken and whoever is on the ground lose it, on purpose ("leaving is no way out of trouble"). So the menu has a line for each, and the guide no longer tells a host whose own line dropped to save and quit.
10. **One text for a host who does not answer.** The friend's game cannot tell a line that dropped from a game that closed, so it says both, with what to do in each. The seconds are only running in the first, and that one comes first.
11. **A drink is what is left when it has done its work.** The count of the shore jobs adds up what one use gives and takes back (`drink_gain`, 10). The nudge that says who needs a thing more (`HandOver.raises`) stays as it was: it looks at the moment.

Left as they were, after a second look: Dayana's blisters, Yunior's page in the libreta, the names on the radio (the contest was designed with the names said), Papo with his ear to the sand and the last strokes of the raft (the ending is a story told after the crossing).

## Solo

Everything here holds with one player, offline: the tests that go with it run that way, but for the nickname of who gets a friend up and the guide's part about friends.

## Risks

- The run flag is new: a run saved between the plane's box and this change has the box and no flag, and its companions say nothing about it.
- The release form's "colour-blind friendly marks" stands: `lo-pasao-se-ve` looked at the HUD as a player without red or green cones sees it and gave shapes and words to what colour alone told.
