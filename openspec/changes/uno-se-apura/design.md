# Design: uno-se-apura

## References

`reference/` was not cloned for this change. Shattered Pixel Dungeon, Brogue CE and DCSS are played by one person, so
none has a friend to leave behind; the one idea they share is known from their play and from our own notes: a step
that cannot be undone and that harms you is asked once more (DCSS asks before a dangerous step), and it is borrowed.
Don't Starve Together (our notes in `docs/REFERENCE_DST.md`) lets the party split between shards at will; that is
rejected here, because our run plays one island at a time and the next one waits for everybody.

## Decisions

1. **A second press, not a vote.** Everybody pressing to leave would hand one idle friend the power to keep the other
   two on the island. A warning costs the careless one a second and leaves the hurried ones free. It is the patrol's
   own warning (`primera-hora`), with its 6 s, and each player has their own.
2. **Only friends who could still come count.** The dead, the captive, the taken and the disconnected do not; one who is
   down does, for they need the others most.
3. **The last tide does not ask.** `force_out` takes everybody.
4. **The tide gives back only what left**, and only as far as those who stay fall short of a raft with what the site
   holds, what they carry and what lies about. So nobody gains by being caught.
5. **The rescue is everybody's goal.** Going for a captive is dangerous and more hands draw the guard apart, so it is
   not dealt to one of them, as water for the fallen is.
6. **"En la luna" is a word and nothing else.** No timer throws anybody out. Whoever is asleep, on the ground or held has
   nothing to do and is never counted. A lookout may well stand still, so it takes 90 s.

## Left as it is

What would need a bigger change in how co-op works is written in `docs/reviews/2026-12-23-the-careless-friend.md`, with a
recommendation for each.
