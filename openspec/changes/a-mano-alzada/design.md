## Context

What is there today (read at `6d50a9e5` and `b8f71c7a`; the reading is in the project files, `v2-specs/facts/h1` and `h3`):

- `IslandTravel.turn_heading` steps the arrow to the next heading and nothing else; there is no "head for this one". Every turn starts building that island in the background, which on a late reef takes seconds.
- The only thing that is everybody's word is the chair on the family's porch (`StayChair`): unanimity, near the chair, no clock; a joiner is not told and a dropped player holds the rest.
- Quick chat has its eight places full and is not there alone. The d-pad and the arrow keys are free while no list is open.
- Any press gets a sleeper up, and at the dominoes table one press ends the game for all (`RestKeeper._input`). Whoever sleeps has the whole HUD covered.
- The first crossing out, by any route, holds the arrow for everybody still ashore.
- `NpcKeeper.call_out` sends a state and an index, and cannot fill a number in. `heading_changed` by peer 0 is silent on purpose: it is how a joiner catches up.
- `docs/REFERENCE_DST.md` rejects votes for running a server ("four friends need no voting"). This is not that: it decides a road, not a person.

## Goals / Non-Goals

**Goals:** four people in four places choose together in under 15 seconds, without stopping; nobody's hand can be missed; the joke is in the minutes; two friends are never stuck; nothing for one player to wait for.

**Non-Goals:** a vote about anything else; a secret one; votes to throw somebody out; votes where El amarillo is not; giving the dead a hand.

## Decisions

- **D1. Only where he is.** The vote needs somebody to call it and read it, and a price worth voting. In the runs and islands without him the last hand on the arrow decides, as today: that is also what every test of the arrow holds.
- **D2. Never with the needle.** With three roads the last hand could not say which of the other two it wants, the arrow starts on the needle, and it can stop being a way while the hands are up. The needle is not on his board anyway. So every vote is between two, ↑ and ↓, and one press is a whole answer.
- **D3. The hold calls it.** It is the hold that turned the arrow, by whoever wanted it turned, so nobody has to learn a thing: the hand that is up first is for the heading the arrow does not show. During a vote a hold is that same hand.
- **D4. The arrow moves once.** Hands do not move it, only the result: each move would build an island, and the raft could leave in the middle for a road nobody chose.
- **D5. Leaving wins over voting.** Counting at the launch would change the road under the feet of whoever has just read it on the arrow. So a crossing that leaves cuts the vote, and goes where the arrow pointed. One who is about to lose can run to the raft; that is allowed, everybody near it goes along, and he has a line for it.
- **D6. A tie.** The plan gave it to the last hand on the arrow, and that makes everybody wait for the last second to raise theirs. The first draft gave it to whoever lost the last vote, and then two players only had to ask again to win. So it goes to whoever lost on an island before: on one island every tie ends the same way, and the turn passes when the party moves on. With two players every vote they disagree on is a tie, so this rule is their whole vote: one fork each. When two lost together and now disagree, the arrow stays.
- **D7. It ends when it is decided.** Waiting for every hand would leave three people waiting for the one at the crabs, and give whoever is losing 15 seconds to reach the raft. Fifteen is the most it takes, on the host's own clock and not the game's, because when everybody sleeps the game runs faster.
- **D8. Who sleeps is not asked.** Their screen is covered and any key gets them up, so a vote at night would cost somebody their rest. If only one is awake, the arrow turns at once: they are the one awake. The dominoes table is not sleep: there the two keys raise the hand and are no reason to break the game.
- **D9. No key of its own.** ↑ and ↓ are free while walking, on the keyboard, on the controller and in every list; a phone touches the row. While a list is open it keeps them, so no press does two things.
- **D10. Hands in color.** *A mano alzada* means that everybody sees who. Four hands in the players' colors say it with no names to fit.
- **D11. One call each on every island.** Nothing else stops one player from calling them again and again, and each opens a card on four screens. The first draft had a wait of half a minute, which was one more clock and punished whoever had missed the vote. This way there are four at most, and whoever missed one has their own. "Your motion is already in the minutes" is the whole rule.
- **D12. A vote that breaks never happened.** The caller drops, the party is taken, only one is left awake, a piece of the needle turns up: one rule for all of them. The arrow stays, nobody lost, nobody's call is spent. Only the launch has a line, because there somebody did something.
- **D13. The end of the vote is the only message.** From it every peer says the minutes with the numbers in its own language, names the heading on its row (also when the arrow did not move) and writes its libreta. A call with an index cannot carry "tres", and a turn by nobody's name is how a joiner catches up in silence.
- **D14. Hands belong to bodies.** A guest has no id to key a hand by, and ids never leave the host. A body is the same after a rejoin, and what is kept with the run is given back to friends as their books are.
- **D15. The minutes are short and the row says the road.** He speaks over his head, which is read from anywhere on the island and holds 80 characters, so the heading goes on the notice row with its small print, as at any turn. By nobody's name: a vote has no author. All of them end in unanimity or in "approved", the ties too, because with two players there is nothing else to hear.
- **D16. Alone he plays both sides.** Two lines and no more: one vote for and one against, and then whoever lost the other time wins. After that the arrow is only an arrow.
- **D17. Ramón does not hear of it.** Who voted what is the party's business, and the libreta keeps it.
- **D18. The bot.** With one bot nothing changes. With several, a turn is a hold and the others raise the hand for what each wanted; it must step the 15 s from the run's clock, because its tree is paused. `tests/manual/coop_full_run.gd` turns no arrow and stays as it is.
- **D19. The number** (15 s) is data. It moves no difficulty.

## References

- **Shattered Pixel Dungeon**, **Brogue CE** and **DCSS** are for one player: none has anything decided among several. What was looked at is how they ask before something that cannot be undone. DCSS (`main.cc`, `_prompt_unique_pan_rune`, with `confirm_prompt`) stops the whole game and wants a written "yes". Rejected: here nothing stops and nobody has to answer. Shattered (`WndOptions.java`) puts a window with buttons in the middle of the screen. Rejected for the same reason, and because four people are doing four things.
- **Don't Starve Together** (wiki: [Console/Don't Starve Together Commands](https://dontstarve.wiki.gg/wiki/Console/Don%27t_Starve_Together_Commands); our `docs/REFERENCE_DST.md`, "Server settings, admin and votes"): players call votes to throw somebody out, go back a day or make a new world. Rejected whole, as our notes already say: those are votes of strangers against somebody. Borrowed: only that a vote is called from anywhere and has a clock.

## Risks / Trade-offs

- **It may be slower than today's quarrel.** It closes as soon as it is decided; the worst case is 15 s, a few times a run, while everybody goes on with what they were doing.
- **"Unanimous" is Fefa's joke too** (island 5). He says it first and about votes that were not; she says it with a goat. If the bot's table of lines shows both in one run too often, hers stays.
- **A tie is most of the votes of two players.** It is meant: it is the only thing that makes the second friend's turn sure to come.
- **After two votes two friends cannot ask a third time.** The road is where the second one left it, and on the raft there is time to regret it.
