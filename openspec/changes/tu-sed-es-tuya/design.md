## Context

`ChangeFloats` draws, on every peer, a line over any player whose meter jumps. It looks for a place over the head, under the feet and at both sides, clear of the HUD's windows, and with none it writes the line over the body all the same. It did not know whose HUD it was in.

## Reference games

- **Shattered Pixel Dungeon** (`sprites/CharSprite.java`, `showStatusWithIcon()`): a number floats only over a figure that is seen. Borrowed: over a friend who is behind a window there is nobody to float it over. Rejected: the same for one's own, because the camera stops at the edge of the island and one's own body can walk under the meters.
- **Brogue CE** (`brogue/IO.c`, `refreshSideBar()`) and **DCSS** (`output.cc`, `print_stats()`): the panel of one's own numbers is a place of its own, and nothing about anybody else is ever written on it. That is the rule.
- **Don't Starve Together** (wiki, "Health", "Hunger", "Sanity"; `docs/REFERENCE_DST.md`): a friend's meters are read on their badge. Ours has the friends' window too, so a line that is not written loses nothing that cannot be read there.

## Decisions

- **D1. `ChangeFloats.whose`** gives the player whose HUD it is (`RunHud`: the body of `local_peer`). With no place for a block, and a body that is not theirs, the block goes unwritten, as it already does for a body off the picture whose line could not be read whole.
- **D2. With none said (`whose` gives null) nothing changes**, for a HUD drawn by itself.
- **D3. Not asked: whether the friend is under a window.** A friend in plain sight between two windows with no room on any side is the same case: the line would be written on one of them.
- **Solo.** One player offline has nobody else: every line is their own and is written.
