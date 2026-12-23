## Context

Seven nodes of the HUD speak for this peer's own player (`VariantWatch`, `NorteWatch`, `FloodWatch`, `HurricaneWatch`, `LightningWatch`, `WeatherWatch`, `MareaWatch`), each with one text a case in its own tuning file, and `SquallForecast` with six drawn from the run's seed. The bubble shows on that peer's screen alone. `nadie-empieza-de-cero` already keeps in the profile the last 600 lines its player heard.

## Decisions

- **D1. The first way stays where it is.** A dozen files, tests and specs read the texts of the islands and the sky. The other ways are in one file, `voz_propia.tres`, one state per thing said, and `OtrosOjos.say` chooses between the first and those. A thing with no state there is said as always.
- **D2. The same memory as talk.** What the player said goes to the list of what they heard, by id, with the run (a saved run keeps it) and then with the profile. The first way has an id too (`propia_norte_1_1`), so it takes its turn like the others. About fifteen of the 600 places a run.
- **D3. Unlike the meter lines, these can be remembered.** A meter line shows over a teammate's head on every screen, so all must work out the same one from the seed (`no-me-repito` D3). These show on one screen, so that screen's profile may choose, and two players side by side may read two ways of the same news.
- **D4. A line said again goes to the end of the list.** A run can have four squalls. Before, a line heard twice in a run kept its first place; now the last time counts, for people's lines too.
- **D5. The squall felt coming still starts at the seed's line**, so two players do not say the same at once, and then looks for the first one not said.
- **D6. An empty raft gets hope, not a joke about its people.** "I hope they're already eating steak sandwiches."

Left as they are: the crossing's calls ("Rock ahead! Paddle right!"), which are orders to read at a glance; the sea cave's lines, which a run seldom has; and the first sight of an animal, said once a profile.

## Reference games

- Shattered Pixel Dungeon (`levels/Level.java` `Feeling`, told by `scenes/GameScene.java`, noted in `cada-cayo-su-nombre`): one line for a kind of floor, the same in every game. Borrowed: the line on entering. Rejected: one wording, since a run here crosses six islands and not twenty-six floors, and each line is read whole.
- DCSS (`dat/database/monspeak.txt`, noted in `el-galleguito`; `zot.cc`, noted in `el-norte`): several texts under one key, drawn by chance, and a clock's warnings always in the same words. Borrowed: several texts under one key. Rejected: chance, which repeats by luck.
- Brogue CE (`RogueMain.c` `levelFeelings`, noted in `cada-cayo-su-nombre`): two depths of forty speak. Nothing borrowed.
- Don't Starve Together (wiki "Hound/DST", noted in `el-norte`): the character says that something is coming, before it comes. Borrowed: the warning in the player's own voice, already in the game. Rejected: that it is always the same sentence for one character.

No code or text was taken from any of them.

## Risks

- A player who learned a warning by its words meets it in other words. Every way names the thing (the norte, the hurricane, the red tide), the weather window still shows its short text, and the sound is the same.
