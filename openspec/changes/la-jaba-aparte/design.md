## Context

Four copies on this machine (`tools/net/bad_line.py --party 4 --acts walk,alive`): walking on the first island, and on the third at night with its 30 animals. Before → after:

| | on the first island | on a full one |
|---|---|---|
| sent to each friend, kbit/s | 364 → 159 | 474 → 272 |
| the host's upload with three friends, kbit/s | 1090 → 480 | 1420 → 820 |

And what a friend on a good line sees of the others while everybody walks, by what the host's line can send (`--relay=--host-up=`):

| the host's upload | how far behind | the longest stop |
|---|---|---|
| 1000 kbit/s | 0.49 s → 0.13 s | 0.16 s → 0.07 s |
| 500 kbit/s | 0.58 s → 0.22 s | 7.5 s → 0.07 s |

## Decisions

- **D1. A second synchronizer, at the pace of a resting animal.** `SyncPace` (`sin-brincos`) already does this for creatures: fast while it changes and 0.4 s after, then twice a second. The bag gets the same. A joiner gets it whole with the first state, as before.
- **D2. Not `REPLICATION_MODE_ON_CHANGE`.** Godot sends those apart and reliable, and repeats them until they are acknowledged. A slot that changes while a line stalls would queue behind everything reliable. A bag said every half second mends itself.
- **D3. Not a tighter form.** A byte an item instead of its name would save as much again, but the names are what lets a friend with one item more or less in their copy still read the rest. Cheaper to say it less often.
- **D4. The bars stay with the place.** They are 28 numbers that move nearly always, and several of them (down, its time left, the cause of a death) are read together with the place.
- **D5. A client puts the last bag it was told back on every state.** As before, so nothing its own copy did to the bag by itself lasts longer than a twentieth of a second.
- **D6. What is sent of a player is in the version stamp.** Taking the bag out of `StateSync` moves every value after it, and both sides read them by their place. The stamp that a source copy and a build compare had the messages and the content names only, so a friend from before this change would have been let in to a broken player. It gets one line for each value the player's scene sends and one for the form of the packed steps (`IntentRuns`), read from the scene itself, so nobody has to remember. Creatures and structures build their lists in code and are not in it: `nos-entendemos` D3 (a stamp that covers all would change with nearly every fix) still holds for the rest.

## References

- **Don't Starve Together** (`docs/REFERENCE_DST.md`, "Client-hosted and dedicated servers"; the wiki's "Dedicated Server"): the host may choose how many times a second everything is told, from 15 to 60, and 15 is the advice, because the host's line pays for each. Borrowed: tell less. Rejected: telling everything less often, because where a friend walks is what one looks at.
- **DCSS**, the web version (`tileweb.cc`, `TilesFramework::_send_player`, `_send_item`): every turn it compares each field with what it last sent and sends only what differs. Borrowed: only what differs, for the bag as a whole. Rejected: field by field, because it needs a line where nothing is lost.
- **Shattered Pixel Dungeon** (`Belongings`, `Bag`) and **Brogue CE** (`Items.c`): one player at one machine; nothing to send.
