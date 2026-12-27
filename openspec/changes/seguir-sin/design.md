# Design: seguir-sin

## References

`reference/` was not cloned for this change. Shattered Pixel Dungeon, Brogue CE and DCSS have one player, so nobody waits
for anybody. In Don't Starve Together (our notes in `docs/REFERENCE_DST.md`) nobody is held by a friend who is away: each
one goes where they like, and the body left behind takes what the night brings. That does not fit a journey that
goes on together. Rejected there and here: a vote to throw somebody out. Nothing is taken.

## Decisions

1. **Only when nobody else is left to play.** One friend ashore at the keys, and there is no offer: they are busy, and
   whoever waits can help them (`desde-la-otra-orilla`). It is never offered over somebody who is dead or whose
   connection is gone: the seat kept for them has its own time.
2. **The friend's own copy of the game decides.** It counts the 30 s from when the call shows on that screen, it hears
   the keys, and only it can say that nobody answered. A friend with a bad line may look absent and not be: for them the
   call comes late and has its whole time, and a key pressed in time is sent before the word that nobody was there.
   With no word at all nothing happens, and 8 s past the time the host ends the call, which can be made again.
3. **Any key counts, in any window.** For the call and for "En la luna" alike: reading the libreta or arranging the
   settings is being there. The window hears it raw, before any menu can swallow it, and the body is held until the key
   is up, so it drops nothing and strikes nobody. The mouse has to move 12 px within half a second.
4. **He lands as if he had crossed.** The party moves on by the road it already had, so the landing, the companions and
   the last island behave as they do when the last friend crosses.
5. **The word of what happened waits for its reader**: from the first key, 8 s more.

## Is leaving the keyboard the best way to cross?

Being carried is free of the sea, so it was looked at. It takes 90 s of doing nothing and 30 s of being called, on an
island where thirst goes on, after every friend has crossed with one pair of hands less. It gives nothing: no meter
rises, and the raft that the friends landed is the same. With two friends one of them still has to build a raft and cross
it. Whoever wants to spare somebody the sea has it easier with them aboard.

## Tried on bad lines

`python3 -I tools/net/bad_line.py --lines casa,movil,cuba,mala --acts moon`: a host on the next shore and a friend taken for
away, called again and again. On every line, from 15 ms to 120 ms with 5 % lost, a key at 2, 15, 29 and 29.8 s after the
call stopped it; so did one at 28 s with the line cut for 4 s, one at 25 s with it cut for 8 s (not tried on the worst one, which had 12 s), and one at 12 s after a call
held back 6 s. With a cut of 12 s two of three lines were lost for good, and the call ended with the friend where they
were. With no key they landed on the next island, alive, 31 to 32 s after the ask.
