# Design: los-recuerdos

## References

- **Shattered Pixel Dungeon** (`Badges.java`: `Badge`, `Badges.unlock`, `validateMonstersSlain`; `HeroClass.isUnlocked`; `windows/WndChallenges.java`): unlocks are earned by deeds recorded on the profile (`GLOBAL` badges), and some open new starting options (classes). Borrowed: deeds counted on the profile across runs, and opening a starting option, here a keepsake. Borrowed: SPD's split, where a run's deeds become profile badges only at the end. Rejected: badges with no effect as the main reward, because the review asks for progress you feel in play.
- **Brogue CE** and **DCSS**: no starting items carry across runs (`RogueMain.c`; DCSS `hiscores.cc`). Their lesson is restraint: a run must stay a run. So keepsakes are small, at most two, and each takes a bag slot.
- **Don't Starve Together** (wiki: Skill Tree, Scrapbook, Hermit Crab; `docs/REFERENCE_DST.md` "Skill trees", "Hermit Crab"): skill points and the scrapbook belong to the account, and some skills open only after a deed (a boss). Borrowed: deed-gated unlocks on the player's own record, and a page that shows what is still closed and how it opens (the scrapbook's empty entries). Rejected: a points tree here; `los-puntos` will do points.

## Decisions

1. **A keepsake is an item in the bag.** §14 and `KeepsakeData` already say so, and the game already protects KEEPSAKE items: never lost overboard, never handed over, never taken by a capture. One slot is the cost.
2. **Unlocks the game cannot count yet are replaced** by deeds it can, so all six open in v1 and solo: the medal (La Vieja's quest is unbuilt) opens by getting up again; the map piece and the Van Van cassette are not in this change (no storm key, and a cassette named after a real band breaks the no-real-people rule; a renamed cassette needs Sabor to work without a Músico). The key (no almendrón route yet) opens with a landing: §14 says a win "unlocks a keepsake". The feather (no `devuelto` yet) opens with any capture scene.
3. **The knot changes from "rafts 25% stronger" to "25% less from rocks and debris".** A stronger raft needs the maximum changed in the beached raft, the crossing, the snapshot and the boards on two scenes plus a sync; the hazard factor is one function every peer already reads. It still makes the raft last longer at sea.
4. **The host trusts the client's choice, but checks the shape.** A client's profile is its own file: the host cannot know a keepsake was earned. It keeps only keepsake files, two at most, no repeats, and equips once a run. TASKS.md already made the same call for El Recomendado ("nothing is gained by cheating it").
5. **Counts are per peer and local.** Each peer counts what its own player did (crossings it finished alive, getting up, a capture scene it was in) and opens keepsakes in its own profile at its run's end. No message carries counts.
6. **The page lives on the title screen**, not inside Ajustes like the oficio, because it is the one place where a player sees that runs add up. The menu's spacing went from 4 to 2 px to fit an eighth button.
