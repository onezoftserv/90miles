class_name Serie
extends RefCounted
## la-serie (build-verification "The series"): which deal this copy makes. Two copies with the same number give the
## same islands, finds, set pieces, people, weather, seas and loose rolls for the same run number. It is neither the
## game's version nor the stamp two copies compare to play together.
## It goes up only when a release deals otherwise than the last release did, or when its maker finds the trip clearly
## easier or harder: never by hand in an ordinary change. `tools/build/serie.py write` raises it and dates it, and
## the card of the last release is docs/release/serie.txt. It is read by that tool, by build.py (which names no older
## release of another series) and by the first line of the game's log (RunTrail). The same with 1 player and with four.

const NUMBER: int = 1
## The date it was raised, as year, month and day: the oldest day a daily of this series can be. Until the first card,
## the day the number was brought in.
const SINCE: int = 20261230
