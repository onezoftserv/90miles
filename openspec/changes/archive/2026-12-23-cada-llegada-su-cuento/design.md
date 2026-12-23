## Context

`EndingScene.pages` turns a scene's lines into the pages the summary plays, filling the slots for the vessel, the loss and the companions. `Finales.close_run` then keeps the ending in the profile. What people ashore, the coast guard and the sea say already goes by what this player has read (`nadie-empieza-de-cero`, `atencion-atencion`); the scene at the end of it all did not.

## Decisions

- **D1. Whole tellings, not a way for each line.** Elsewhere each line is picked alone. A scene is read in one go, and its pages answer each other: who picks up the phone, then what they say. So a telling is written as one, and a number picks it.
- **D2. What was read decides, not chance.** The next telling of an ending is the first this profile never read, and then the one it has read the fewest times. Someone who lands alone five times and then with everybody reads the first telling of "Todos".
- **D3. One telling for the party, picked by the host's profile.** `el-mismo-final` made every peer read the same pages, and friends talk over an ending as they read it. The coast guard's calls go by each player's own profile because a call lasts three seconds and nobody discusses it. The host packs its next telling of each ending into one number of the run's state as the run is built, so a late joiner has it too, and nothing is sent at the end, when connections drop. Each profile counts the telling it read, so a friend who read the second with others gets another one alone. Rejected: each screen by its own count, which is simpler and breaks the rule above.
- **D4. The other words are data beside the first.** A scene gains the states `telling_2` and `telling_3`, whose line `ending_solo_sand_2` stands for `ending_solo_sand`. Slots and conditions are read on the first telling's line, so a page shows in every telling or in none, and a line somebody forgets to write shows as it was. A fourth telling is a state more and no code.
- **D5. What was read lives with the lifetime counts.** `read_<ending>_<telling>` in `Perfil.counts`, added as the ending is kept. A profile that had read an ending before this has read its first telling once.
- **D6. The people in a scene have two ways, not three.** A companion's page shows only when they travelled, so it comes back less often than the scene around it. The second way is a second state of the same name in their talk, the shape every other line of theirs already has, and the scene takes them in turn: way `telling % ways`. With three tellings of a scene and two of a person, the same pair of them comes back after six landings; for that the number the host sends goes on counting through a second round of the tellings, or Papo would step ashore in the same words on the third landing and the fourth.

## Reference games

`reference/` was not cloned here; these are what earlier changes noted from it.

- Shattered Pixel Dungeon (`journal/Document.java`, noted in `el-diario-y-el-sobre`: each page of a document is not found, found or read). Borrowed: what was read is remembered, page by page there and telling by telling here. Its win scene (`scenes/SurfaceScene.java`, noted in `el-estrecho`) changes with who came along; ours already does.
- Brogue CE (`RogueMain.c` `victory`, noted in `los-finales`): two win texts, picked by what was carried out. Rejected for this: a landing should read fresh without having to be a better one.
- DCSS (`hiscores.cc` `death_description`, same note): the words of an ending are put together from the run's facts. Kept: the vessel, the loss and the epilogue lines still come from the run in every telling.
- Don't Starve Together (same note): no ending at all. Nothing to borrow.

No code or text was taken from any of them.

## Risks

- A joke over a loss. The loss page of each telling keeps the ones who are missing at the center and ends on something they would laugh at. A second reader went through them with that question.
- A telling could contradict the picture behind it. The pictures show the shore, the vessel, the phone, the pier and the chairs; no telling moves the scene elsewhere.
