# Design: quien-fue

## References

These are matters of who reads what, and no mechanic is new. Don't Starve Together (our notes in `docs/REFERENCE_DST.md`)
names the player in its announcements of who joined, left or died: borrowed, as an idea. Shattered Pixel Dungeon, Brogue CE
and DCSS are played by one person and have no such case.

## Decisions

### D1. One departure, one line that names whoever left

Before a launch that leaves a friend, that friend already reads "Yuni se va ya. ¡Corre o pega un grito, que te deja!"
(`uno-se-apura`). After it, up to three lines could come in the same second: the raft's note, the heading's line and a new
"Yuni se fue sin ti." So the new line is the last resort, said only where nothing else has just named the same players:

| Left by | Fork ahead | Whoever stays reads |
| --- | --- | --- |
| the raft | no | the raft's note |
| the raft | yes | the raft's note, and the heading's line on the row |
| another way | yes | the heading's line, which says who and where to |
| another way | no | "Yuni se fue sin ti." |

It is said with the raft too where the island lays no wood for another and so has no note (the last bar), and where two
leave at once under a heading, whose line then names nobody. The raft's note and the heading's line stay together: one says
that there is wood for another raft, the other that the arrow no longer turns, and they stand in two windows. The warning
leaves the row as they go, because by then nobody can run for it.

The raft's note is no witness for somebody asleep. When the last one up puts to sea, the eyes of whoever lies ashore close
(`con-un-ojo-abierto`) and the note's ten seconds run out in the dark, while the notice row's time stands still there. So
for them (`RestKeeper.sleeps_on`) the note does not silence the line, and they read it on getting up. With a friend still
up, or waiting for a raft that has gone, they see the note and nothing more. That a note runs out behind closed eyes is
older than this change and stays: to hold it would change what somebody alone reads on waking.

It goes through the queue that says who came and who came back, as an alert, because news is written over by the next news
and this is said once. But that queue covers an alert on show and says it again afterwards, which made the raid's one line
six seconds late. Nothing can be done any more about who left, so this one line waits for an alert that is said only once.

`RunHud` asks what is on show (`NoteLabel.shows`, `RumboWords.named_left`) and not which route it was, so it stays true if
another island or another route gains a note.

### D2. The heading's line names one, not two

`lo-dicho-dicho` D1 chose "somebody left" because one may have left or three. That holds for three; when exactly one has
left there is a name. The keeper's signal is untouched: the routes write who left before they say so.

### D3. The crew words say where from where

"En la mar" and "Ya cruzó" depend on who reads, so they are not in `state_word`, which every screen shares. Dead,
disconnected, down, held, silent, resting and idle come first. They are worked out from what each peer already has.
"Ya cruzó" is for who is held on the next shore, and not for whoever has left and rides nothing: a client hears of the
departure one message before the crossing's plan, and would read it at the very launch.

### D4. "Volvió la señal" closes a drop as well

No third pair of lines. A friend given up as gone is held as one whose signal is away, whether a silence came first or
not, and the same line closes it. The drop itself still has no line, by the older decision: the row says "Sin conexión".
On the phone they have their own pair and are not held here too.

### D5. The end of the wait, and not its beginning

"No volvió" is all that is said, and not that they are out of the run: in a run its host keeps they may come back with
their things. Somebody who died while away has already been told as a death.

### D6. A word taken back by a death says nothing

The host says so in the message (`died`, last and with a default), because the client's copy of that body may hear of the
death after it.

### D7. A newcomer aboard keeps their line

"Venías de polizón y ya te vieron" is right of one or three.

## Left as it is

- The count in the sleeper's own line ("1 de 2 descansando. Falta Papo") already names the friend.
- Whoever waits on the next shore reads whom they wait for in the shell's label, which `desde-la-otra-orilla` moves.
