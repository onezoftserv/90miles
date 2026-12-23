## What was wrong

`CoopSession.show_bubble` replaces whatever is over the speaker's head. Only three of its callers looked first (`VariantWatch`, `SmokeSigns`, `AlbumKeeper`); seven did not. Found by timing every line on the screen in three drawn runs (seeds 3903, 3911 and 3912, one of them for four): the way to leave in the rain 0.5 s of 7.8, the sunstroke's cure 1.0 s of 5.9, the smoke 2.5 s of 5.9.

## Reference games

- **Brogue CE** (`IO.c`, `message` and `displayMoreSign`; `Combat.c`, `combatMessage`): lines are kept in the order they came, and one that must be read holds the next until a key. Borrowed: the order, and that nothing is lost. Rejected: the key, in a game that does not stop.
- **DCSS** (`message.cc`, `message_window` and `more`): a full window asks before it scrolls away what has not been seen. Borrowed as the same idea with time in place of a key.
- **Shattered Pixel Dungeon** (`ui/GameLog.java`): the last three lines stay in a corner. Rejected here: what a person says is read over their head, and the libreta keeps what matters.
- **Don't Starve Together** (wiki, "Characters"): the character says one line at a time and a new one takes the old one's place. That is what we had, and it works there because few things speak at once.

## Decisions

1. **The queue is on the bubble**, not in a new keeper: it lives as long as somebody is speaking, follows them, and goes with them.
2. **Read, not gone.** The next line comes when the one on show has had its reading time (1.5 s and 0.07 s a letter), even if it was to stay longer.
3. **The caller says which kind it is**: `say_in_turn` waits, `show_bubble` does not. The signs at the view's edge (smoke, the rag on a pole) begin only when nobody is speaking (`EdgeSign._say_once`), and are said again if they are cut. The cave filling with water, lightning beside you and a wound stay with `show_bubble`. A wound's line looks first whether the player is speaking (`MeterVoices._quiet`); it now passes over a line that waited its turn, because with a queue there is no moment without one, and a drip of manchineel lasts ten seconds.
4. **Fifteen seconds at most.** Two long lines fit in that; a third would talk of a rain that has passed.
5. **Nobody repeats what was understood.** Six tenths of the reading time are enough, counting every time the line was up: in a drawn run "Humo por allá" was cut at three and a half seconds of its four and a half, twice, and said three times.
6. **Whoever goes down says nothing more**: the lines that waited go.
7. **What was said at sea stays at sea.** In two real windows a friend stood on the second beach saying "Out here there's nowhere to catch your breath". A line is about where its speaker is, so it goes, with whatever waited behind it, when they are taken aboard or set down (`CoopSession.fall_silent`, from `Crossing._bind_body` and `IslandArrival.land`, which run on every screen).

## Solo

Everything here is one player and what they say. The test is one offline player.
