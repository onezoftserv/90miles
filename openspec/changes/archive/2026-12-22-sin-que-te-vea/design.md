## Reference games

- **Shattered Pixel Dungeon** (`MeleeWeapon.info`): the item window gives the damage range and what is special about the weapon. Borrowed: the numbers on the item's own card.
- **DCSS** (`_append_weapon_stats`, and the note on stabbing, in `describe.cc`): base damage, delay, and that a blade is good against the unaware. Borrowed: the surprise is said on the weapon it favours.
- **Brogue CE** (`attack` in `Combat.c`): triple on an unaware creature, five times with a dagger. Our rule already follows it.
- **Don't Starve Together** (wiki: *Weapons*): no numbers in the game; players read the wiki. Rejected.

## Decisions

- **D1, the result and not the factor.** "60" answers "will it die?" better than "x3".
- **D2, the fight's own function.** `Pelea.hit_of` serves the blow and the card, so they cannot disagree.
- **D3, no speed.** The periods are 0.55 to 0.9 s; the arm shows it.
- **Solo.** The card is each player's own; the tests are one player offline.
