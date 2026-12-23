# Design: el-que-se-va-primero

## References
- **Don't Starve Together** (`docs/REFERENCE_DST.md`, "When a player disconnects", "Rollback and autosave"): as far as our notes can tell (they mark it unverified), the server keeps a leaver's character and gives it back. Borrowed: the friend's part waits. Rejected: the body vanishing at once, which there lets people leave a fight.
- **Shattered Pixel Dungeon, Brogue CE, DCSS**: one player, whose save is their own. DCSS's name before going on was borrowed by `seguir-juntos`; the guest's title does the same with the host's name. (`reference/` was not cloned for this change.)

## Decisions
1. **This turns around one of `seguir-juntos`' known limits.** It kept a leaver out because waiting "would also let anybody drop out of danger". The danger is already paid: the body lies there for 90 s for anything to find it. So the part waits only for a body that comes out of that alive, standing and free. Down, caught or dead is as before.
2. **What they carry goes with them.** It was erased until now, so the party loses nothing it had. Laying it down would be kinder to who stays and would rob who left. The secret's pieces still stay, by their own rule.
3. **Two rows for who left on this island:** what they arrived with, for the file, which counts losses as for anybody aboard, and what they left with, for coming back before the party moves on. At the next island the second is their part.
4. **Their id is theirs while away,** as for anybody the run remembers: another secret joins as a stranger.
5. **In a summary they still count as lost** if the run ends without them. Changing that would let a friend who never came back "land".
6. **Minutes and not things:** the list of what goes back would be long and mostly driftwood.
7. **25 minutes, at a landing only.** It is news, below any warning, and never stops the game.
8. **The guest is asked once.** They may well want another run with other people.

## Known limits
- If the host gives the run up instead of saving it, the guest's title speaks of it for up to 30 days. It says "Si Yuni guardó el viaje".
- The run still lives on one computer. Moving it to another is not offered.
