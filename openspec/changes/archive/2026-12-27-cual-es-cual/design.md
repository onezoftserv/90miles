# Design: cual-es-cual

## How it was looked at
Four real windows of the game (`game/tests/manual/two_windows.gd`), two in Spanish and two in English, by key and with a controller: the lobby, "Tu pinta", the sandbar by day and by night, the water, the raft, the map, a friend who leaves and comes back, a second trip. Names: 16 letters, accents and ñ, accents in separate pieces, an empty one, two the same, two that differ in an accent, one that is a menu's word.

## References
`reference/` is not in this copy of the project and could not be cloned from here, so the three roguelikes were not read again; what is said of them comes from the earlier designs named.

- **Shattered Pixel Dungeon**: a health strip over a head only while it is not full (`CharHealthIndicator`, read in `ui-shell`'s design). Kept for the strip; the name now also shows without it. The game is for one player and has no friend to name.
- **Brogue CE, DCSS**: played alone. Nothing borrowed or rejected.
- **Don't Starve Together**: the wiki's "Skins" and "Wardrobe" pages (read for `la-pinta`): looks picked by each player, seen by all, drawing only. Kept: a picked look is never touched. The pages "Character clothes" and "Characters/DST" were read for this change and say nothing of how two players of one character are told apart, of names over heads or of the map. The study's row on pointers (`teammate-pointers`): each player's mark in their own colour. Borrowed for the map's squares and the names over the heads.

## Decisions
- **D1, the hair is what must differ.** Up close the seat's colour tells four friends apart, and no two share it. In the water, in the dark and from behind only the hair does. So `CrewLooks.unlike` compares hairs, not whole looks.
- **D2, only a look nobody picked is changed.** The player who picks gives up nothing. Two friends who both pick the same hair keep it, and "Tu pinta" says so to each. Rejected: refusing a taken hair, because friends may want to be twins.
- **D3, the usual look keeps its body and skin.** Only the hair changes, first to another that body usually has, so whoever never opens "Tu pinta" still looks as the game drew them.
- **D4, a place is kept by the player's own number** (`PlayerIdentity.id`), which the host already has. It was kept by the number of the connection, which is new each time. In the lobby whoever comes takes: the place they had with this host, or the lowest that nobody aboard has and nobody away had, or the lowest free.
- **D5, from one evening to the next in the settings, not in a new file.** `[crew]`, the twelve who played last. It is a colour and not progress: when it is lost, places are dealt as before. A kept trip deals from its own rows and not from these, so nobody else's memory goes before its people. Seen beside `la-firma`: only the public number is kept, never what proves it.
- **D6, the host is the first seat, and says so to the rest.** Its place was only assumed, so a friend with the first place kept from another evening could have taken it.
- **D7, a name over whoever is hard to see, and no more.** `HardToSee` asks what this screen draws: the dark (`NightDarkness.hides`, the same lights and the same edge), the fog (`FogOverlay.hides`), the water. In the water only with two or more friends, because one head can only be that one. The sea's night never hides the raft's people: it is drawn half as dark. Rejected: names always, which cover the island, the talk and the prompts.
- **D8, a second of grace.** At the edge of a light the name blinked with each step (`NameTag.LINGER_S`).
- **D9, the map's friends are squares and not pins.** The crew list already ties a square to a name. One's own pin is red and stands on its tip; three more pins beside it would hide it, so it stays the only one, drawn last. A square that would lie under one's own pin or on another's steps beside it.
- **D10, colour is never alone.** The legend, the arrows and the heads carry the name too.
- **D11, short names are told apart as a group.** `ShortNames` gives each a start that is nobody else's: "José Luis" and "José Ángel" where there is room and "José L" and "José Á" where there is little; "Yu", "Yo", "Ya". Two of one name carry their number.
- **D12, the ñ is a letter.** For `GameSettings.same_name`, José is jose, but Ñico is not Nico.
- **D13, 14 px on the raft, 11 for four.** At 8 px the two in front hid the one behind. At 14 every figure is clear, but four take 42 px, and a worn balsa has boards for 34 (`test_la_balsa_de_verdad.gd`): the four stand 11 px apart. Alone the player starts where they always did.

## What is left as it is
- Two friends who pick the same whole look, in their two colours. They were told.
- The rider who sits behind another once they walk about the deck.
- A name longer than 16 letters is cut as it is typed, as before.
