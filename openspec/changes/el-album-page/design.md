# Design: el-album-page

## References

- **Don't Starve Together** (wiki "Scrapbook"; mirror `screens/redux/scrapbookscreen.lua`): a book of entries by category with unknown entries shown as blanks and a count of what is filled. Borrowed: blanks for unmet kinds, the count in the heading. Rejected: categories and stat panels (13 kinds fit on one page).
- **Shattered Pixel Dungeon** `journal/Bestiary.java` (`isSeen`) and `windows/WndJournal.java`: the journal lists every monster, unseen ones as unknown. Borrowed: one list, unseen shown as unknown.
- **Brogue CE** `Monsters.c` `monsterDetails`: text grows with knowledge. Borrowed: a met kind shows the line it earned.
- **DCSS** `describe.cc` `get_monster_db_desc`: a database line per monster. Borrowed: the line is data on `CreatureData`.

## Decisions

- The page finds the album through the node path `Travel/Album` and reads its `perfil` property, the same way it finds the apuntes keeper, so the page script names no keeper class.
- The page redraws when the count seen or killed changes, or the locale does.
