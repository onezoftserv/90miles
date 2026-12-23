## Context

`OficioScreen` lists the background files and writes five labels about the focused one. `PintaScreen` steps three rows and draws the first slot's figure at three times its size. Both open over the title, Ajustes and the lobby. `BackgroundData.portrait` has waited for its picture since the data model was written.

## Reference games

- **Shattered Pixel Dungeon**: `windows/WndHeroInfo.java` (`HeroInfoTab`) puts an item's picture beside each paragraph about a hero, and `scenes/HeroSelectScene.java` changes the picture behind the screen with the hero picked (`background.texture(cl.splashArt())`). Borrowed: a picture beside each fact, and a picture per choice that changes at once. Rejected: a second window for the facts; here they stay on the first one.
- **DCSS**: `newgame.cc` (`UINewGameMenu`) keeps the descriptions of all the choices in one `Switcher`, so the room under the list is the tallest one's and nothing moves. Borrowed: the window keeps the height of its longest oficio.
- **Brogue CE**: one player and no choice of who; nothing to compare.
- **Don't Starve Together** (wiki pages "Characters/DST" and "Character clothes"): each character is told by a portrait, a line, and the things they start with. Borrowed: the things carried shown as things. Rejected: a portrait of somebody else; here the player's own figure is the one in the picture, because the oficio is a past and not a person.

## Decisions

1. **A place and not a face.** The player already chose their face in "Tu pinta"; a painted fisherman beside it would be another person. A place says the trade at a glance, needs no words, and lets their own figure stand in it.
2. **At the game's own pixels**: 112x64, with the figure at 16x28 as on the island and in the lobby. Every scene leaves the same spot free (`FEET` in `tools/art/oficios.py`, `OficioScene.FEET`), so one figure fits all seven.
3. **The pictures hold no lettering, sign or emblem**: the banner and the eye chart are marks, the clinic has no cross.
4. **The marks beside the lines** (a star, a hammer, a bag, a small cloud, and the flag of the oficios that landed, antes-de-zarpar) are the same for every oficio, so the eye finds the manía without reading. The words stay whole: nothing is told by a picture alone.
5. **The mirror is drawn at a third of its size** (36x40) and shown at the figure's own scale, so both have the same pixels.
6. **`StepRow` is a `Button`**: Enter, A and a click go on as before, and the gamepad's left and right still step. Only a press that begins on the left arrow goes back.
7. **An oficio's flag stands at the right end of its button**, since its tool now stands at the left, and its landings have a row of their own under the manía with the same flag.
8. **The room for the words is worked out from the texts** before the first frame (`_keep_height`), not by laying each one out: seven layouts would show.

## Risks

- A new background without a picture shows its words alone, and `test_cada_oficio_su_lugar.gd` names it.
- A longer description in either language makes the window taller for all seven; the test fails when it leaves the picture.
