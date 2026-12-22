## Reference games

- **DCSS** (`_announce_goal_message` in `main.cc`, `welcome_spam` in `miscname.txt`): a new game greets with a random line out of a list. Borrowed: the first line of a run is not always the same. Rejected: a random one, which can be the one of the game before.
- **Shattered Pixel Dungeon** (`Document.INTROS`, `WelcomeScene`): the story of each region is told the first time and stays in the journal as read. Borrowed: the game knows what was already told. Rejected: telling it once; here somebody is left on the shore on every trip.
- **Brogue CE** (`initializeRogue` in `RogueMain.c`): one welcome, the same words every time. Nothing taken.
- **Don't Starve Together** (wiki page "Maxwell"): the same few words open every world, spoken by whoever brought you there. Borrowed: the opening is somebody's voice and not a menu's. Nothing of its text.

## Decisions

- **From the seed's own place on.** The search starts where the seed points, so a first run opens on the same promise as before and one seed still opens a new profile on one promise.
- **Read means finished.** Only a run that ends counts its promise, like the rest of the libreta. A run abandoned or left for later opens on the same one again: that trip is still to be made.
- **The answer goes by the promise's place in its list**, not by the seed, so the landing always answers the promise that was made.
- **In co-op** each player's own profile decides, so two friends with different histories may once in a while leave the same person behind. Nobody sees another player's card, and to rule it out the promises read would have to travel.
- **The profile already has the room** (`Perfil.MAX_READ`, 256); the test that counts the lines that take turns now counts these too.
- **Fun**, with the trouble as the joke: the refrigerator that did not get cold and the buyer who does not know, the doctor's queue that hides you till Thursday, the dog and the neighbour who both turn their faces, the abuela who played your birthday on the bolita and wrote down her half.
- **Solo**: every test has exactly one offline player.
