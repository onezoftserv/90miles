# Design: cabos-de-los-textos

## Reference games

- **Shattered Pixel Dungeon**, **Brogue CE** and **DCSS** write to a log or a message line that takes turns and asks for a key when it is full, so a long message is never cut. The page that waits its turn is ours already (`NoticePages`). Nothing new borrowed.
- **Don't Starve Together** (our notes in `docs/REFERENCE_DST.md`): what a character says is always over their head, one line at a time. Nothing borrowed.

## Decisions

**D1. One look, not a time.** `PhoneThrift` takes half of what only tells in one picture and half in the next, so whatever the bars and the body tell of one moment is at most one picture apart. One look let go by is enough whoever goes first, and on a computer it is one frame.

**D2. Pages, not shorter lines.** The English line of the river mouth could be shortened, but two lines of the reefs are as long when the way they name is "southeast". A line of one or two rows shows as before, for its own time.

**D3. Only the hunger is kept.** The word about a pill is lost with a kept run too. The dose is counted by then and the badge shows what it did, so nothing is owed to the player.
