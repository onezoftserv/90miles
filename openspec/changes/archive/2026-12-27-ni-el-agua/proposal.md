# Proposal: ni-el-agua

## Why
Another reader went through `sin-fiarse-del-color` once it was in, against its own rules, and found four places where they did not hold:

- **The water on the map.** Where one stands up and where one swims, with whatever swims there, were two blues (1.8:1), and for whoever sees no blue hardly that.
- **The tide's dots.** While the tide warns, the one that is left is orange and the ones that went out were a grey only 2.3:1 from it, just when they are counted.
- **The ring round a note of the libreta.** Going up to a note that was above what was in view cut the top of its ring, and with the usual letters its first line too.
- **A lone friend's arrow.** It says the start of their name when the raft's arrow has no picture beside it. The older rule still said that it never does.

## What Changes
- The shallows on the map have short lines that lie down, as shoals have on a paper chart. Water where one swims, blue or green, stays plain.
- The tide's dots that went out are darker: 3.5:1 from the orange, 10:1 from the cream.
- A note of the libreta is brought into view with its ring, going up to it and when Enter brings it back.
- The two rules about arrows say the same.

## Impact
- Specs: `ui-shell`.
- Code: `map_tuning.tres`, `tide_mark.gd`, `libreta_page.gd`; one picture more on the map (`libreta.py`).
- Drawing only. With exactly 1 player, offline, all of it is the same.
