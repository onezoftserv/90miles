## Decisions

1. **A head is a file.** `LookPart` says how it is won (`won_by_item`, or `won_by_count` and `won_need`), so a new hat is a drawing and a `.tres`.
2. **Worn, not found.** Picking a hat up shows nothing; putting it on is the moment. The host sets the run flag `puesto_<item>`, which every peer already holds, so the whole party wins the one hat of the secret cay.
3. **The host does not check that a look was won**, as it does not for keepsakes: the profile is its owner's and a look gives nothing. It does check that the head exists.
4. **Secrecy.** Heads left to win are never listed or counted. The line that some exist ignores those won by a secret item.
5. **The companions' own heads stay theirs** (`la-pinta`). The yarey hats share Tomás's hat, over black hair.
6. **No outfits.** The clothing is the seat's colour, which tells players apart.
7. **`Estrenos` is apart from `Pinta`.** The player's look loads `Pinta`; with the profile in it, scenes loaded each other in a circle.

## Reference games

- **Shattered Pixel Dungeon** (`Badges.java`: feats kept across runs, some opening hero classes). *Borrowed*: a feat of one run opens something kept by the install. *Rejected*: a list of what is missing.
- **Brogue CE** and **DCSS**: no cosmetic unlock looked for; nothing borrowed.
- **Don't Starve Together** (`docs/REFERENCE_DST.md`, whose crafting notes already reject its skins). *Rejected* again: looks given by the shop or by chance; here each has its deed.
