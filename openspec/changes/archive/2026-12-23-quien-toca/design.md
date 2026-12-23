# Design: quien-toca

## References
- **Shattered Pixel Dungeon, Brogue CE, DCSS**: nobody joins anybody's run there. Nothing to borrow. (`reference/` was not cloned for this change.)
- **Don't Starve Together**: our notes (`docs/REFERENCE_DST.md`) say nothing on what a full or mismatched server answers. Nothing borrowed.

## Decisions
1. **The refused friend hangs up, not the host.** Sending the refusal at once does not help: over a real connection it still arrives in the same read as the close. `_awaiting`, the list of who has seconds left to ask to join, already closes who overstays, so a refused peer goes on it with `REFUSED_LEAVES_S`. Meanwhile they keep the one connection past a full party; two seconds of that are nothing beside the 15 to 30 a crash takes to be noticed.
2. **The host learns what it already knew.** Each side reads the other's version before anything else, so nothing new is sent. The version comes from a stranger: `NetVersion.version_in` cuts it to 16 characters. The name goes through `GameSettings.clean_name`.
3. **Only in the lobby.** In a run the host is busy, and the friend who could not come in has read why.
4. **45 seconds:** long enough for a friend to paste an invitation, short enough to read before giving up. On a phone the note keeps its own text.
5. **Only numbers are read as meant.** A text with any letter stays as typed.

## Left alone
- A crashed friend's seat stays taken for 15 to 30 seconds. They get it back themselves at once; only a stranger has to wait, and now reads why.
