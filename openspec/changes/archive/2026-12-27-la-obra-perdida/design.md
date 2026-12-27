## Context

`la-pausa-larga` D1 begins the island again instead of storing it, and D2 keeps the worse of the body that landed and the body that left. Each is right alone. Together they charge the player twice for one stay: the work is undone and its cost is not. The hours are charged too, which is meant.

## Reference games

- **Shattered Pixel Dungeon** (`Dungeon.saveAll`), **DCSS** (`files.cc`, `save_game`) and **Brogue CE** (`Recordings.c`, `saveGameNoPrompt`): borrowed as one idea. In all three the hero's hunger and the floor they stand on are saved together, or played again together. None gives back the floor and keeps the hunger. We can't store the floor (`la-pausa-larga` D1), so the body follows it part of the way.
- **Don't Starve Together** (wiki: Console, rollback): rejected as before. A rollback returns the world and the bodies whole, and a player could undo any mistake with it.

## Decisions

1. **Thirst, hunger and energy only.** They are what work is paid with. Health, wounds, Ánimo and the spare revive are what mistakes cost, and stopping still undoes no mistake.
2. **A share and not all of it, 0.85.** With all of it, a dry player could leave and go on for ever on an island with no water left. With a share each stop is worth less: 85, 72, 61. Tried on the bot, 0.7 still left 9 of 20 dead of thirst on the first island, and 1.0 did no better than 0.85 over the whole run on the seeds that 0.7 lost.
3. **Of what they landed with.** Whoever came ashore at 20 thirst goes on with 17 at the least, not with 85.
4. **Not to whoever lies dying.** In a last stand the seconds go on as they were, and so does what caused it. Closing the window saves nobody.
5. **Not a rule about difficulty.** `a-solas` and its numbers stay as they are: a run that nobody leaves is the same to the last drop.
6. **Companions too**, of thirst and hunger, which is all they spend. A friend who dies because the game was closed is the same fault.
7. **The question of "Guardar y salir" says what comes back.** The lone player's line and the players' guide said that what was lost stays lost, which is no longer so of thirst, hunger and energy, at the one moment it matters. The host's line never said it and keeps its words.

## Known limits

The bot lies down, in the shade or at night by a fire, only to mend its health and never for being tired. It does not drink the rain, and waits for a squall to pass with its raft built. A person dies less often than it does, with this change and without.
