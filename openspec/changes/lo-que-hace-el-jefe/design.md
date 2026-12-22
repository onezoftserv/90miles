## Reference games

- **Shattered Pixel Dungeon** (`BossHealthBar.java`, `assignBoss`, `bleed`): one bar for every boss, and its skull turns red when the boss changes how it fights. Borrowed: the bar tells the boss's state, not only its health. Rejected: colour alone, which a newcomer cannot read.
- **Brogue CE** (`Monsters.c`, `monsterDetails`): a monster's description is built from what that monster can do and is doing now. Borrowed: words that follow the monster's own state.
- **DCSS**: no boss bar and no timed shelter. Nothing borrowed.
- **Don't Starve Together** (wiki: "Hound", in `docs/REFERENCE_DST.md`): a wave is announced more than once, louder each time, with the character's comments. Borrowed: a danger with a countdown is told more than once and in more than one place. Rejected: leaving what to do about it unsaid.

## Decisions

- **Lines are data** (`CreatureData.bar_lines`), keyed by the brain's state, so a new boss brings its own words and no script changes. The tiger's lines move there, and she gains three for the water: circling, about to bite, striking. They speak of "the one who swims", because in co-op everyone near reads them.
- **The order: asleep, about to hit, what it is doing, furious, the usual.** A boss with no line for a moment falls to the next, so El Viejo never reads "¡Está brava!".
- **Read from what every peer already holds** (state, sleep, health). Nothing new is sent.
- **The storm in the goal row, not in a new window.** The row is where a player looks for what to do. Until a minute before the storm the usual goals go on, because those two minutes are worth spending; an untied raft comes first until 30 s before.
- **The nearest roof as the crow flies**, named with the words the landing lines use. No distance: the row has room for 27 glyphs, and on the storm key every roof is within half a minute's walk.
- **Solo.** Each player's row reads their own place and the raft; alone nothing differs. Nobody else is needed to tie or to shelter.
