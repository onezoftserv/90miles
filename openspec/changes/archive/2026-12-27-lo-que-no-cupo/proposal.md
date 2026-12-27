## Why

`una-vuelta-mas` stopped drawing a friend's words in pieces: with no room for the whole line, none of it is drawn, and a quick-chat phrase is written at the view's edge instead. A second reader held its words against the game and found where that was not true:

- At sea no phrase was ever written beside anybody. On a raft of four, a friend's "¡Cuidao!" could find no room and be shown nowhere, and it could lose its place to somebody's thought about the heat. The same ashore with the crafting list, a trade or a sign open.
- The plate of a phrase with no room went after two and a half seconds, with its bubble, and not after its four.
- A dead friend's crab still told half a joke behind the meters, and counted as one of the island's people.
- A line of the body that nobody could read here was remembered as read.
- While La captura hides the HUD, its windows still pushed words about.

The tool that plays whole runs had never shown a host's HUD: its four players share one offline session, and the shell gave it the HUD of somebody who plays alone, with no window of teammates and no plates; and its bots never use the wheel. With both mended it found three more:

- On the last island the tide's countdown went under the teammates' window: "Sube la marea 2:3".
- On a full raft, a player's own line that the others' had pushed up ended behind the crossing's bar while there was sea to spare under the raft, only because somebody's short word already hung there.
- A cry from somebody far off was written nowhere when a notice stood along that edge.

Two texts of the same change promised more than the game does: that a hidden line "is said again another time", and that nothing the tool found lasted "more than three frames".

## What Changes

- A phrase from the wheel that finds no room is written at the nearest free place, with an arrow toward whoever says it, for its whole four seconds of the reader's: ashore, on a crossing the two share, with a list, a trade or a sign open, and in La captura's scene. Only a whole screen hides it.
- One said from out of view whose edge is taken stands a step inside the picture.
- `sin-llamada` writes a phrase from another place in the notice row. "Another place" is now asked in one way by both: one island, or one crossing. Two friends on two boats, or one at sea and one waiting on the next shore, used to fall between the two. Whoever watches a teammate is where that teammate is, and a dead player who walks as a crab is where the crab is.
- A phrase from the wheel keeps its place against a player's own thought.
- A line that finds the place under its speaker taken goes on below what hangs there.
- Beside the teammates' window the tide's countdown says "Marea 2:30" where the step's own words do not fit.
- What a crab says is its player's, for every rule about whose words these are.
- A friend's line of the body counts as heard here only once it has been drawn long enough to be read.
- While a phrase's bubble can be read there is no plate, also with the speaker's feet just out of the picture.
- What was said in one place is not read in the next. If only one of the two leaves, the other's phrase goes to the notice row.
- A spot somebody pointed at stays for those ashore when whoever pointed has left.
- In La captura's scene, words keep clear of the black bars and of the window of whoever speaks.
- A HUD window that La captura has put away is in nobody's way.
- `words_watch` shows a host's HUD in a run of two to four, can make friends call out (`--calls=6`), and also looks at the plates of the bubbles, the names beside the arrows, a boss's plate, and what the picture's edge cuts, and says how many seconds of the run each lasted.
- The papers of `una-vuelta-mas` say what it does.

## Impact

- Specs: `ui-shell`, `art-pass`, `guardacostas-stealth`.
- Code: `party_marks.gd`, `run_hud.gd`, `speech_bubble.gd`, `coop_session.gd` (`show_quick_chat`), `meter_voices.gd`, `flood_watch.gd`, `cangrejo_look.gd`, `cangrejos.gd`; the tool `words_watch.gd`.
- Drawing only: nothing is sent or saved but the list of lines this player has read. With exactly 1 player, offline, there is no friend, no plate and no crab. What changes is that La captura's hidden windows push no words and its bars do, and that a line of the player's with somebody's of the island over and under it goes on below.
