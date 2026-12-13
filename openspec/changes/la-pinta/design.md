# Design: la-pinta

## Decisions (each with its reason)

- **D1 One string, three parts.** `"body:skin:hair"` fits the join request, the spawner's data and the settings file as one value, and `Pinta.checked` rebuilds it from the lists, so nothing off them (a companion's head, a soldier's uniform, a bad skin row) can be drawn on a player. Rejected: a Dictionary (every hop would need its own key checks), and a look file id (one file per combination, 48 files).
- **D2 Empty is the seat's look.** A fresh install, an old settings file and a broken value all read as `""`, which draws the seat's look exactly as before. Nobody's game changes until they pick.
- **D3 The seat keeps the clothes.** `Pinta.apply` changes the body, skin row and hair of the seat's look and keeps its outfit and item, and the shader keeps colouring the clothing by seat. The doc listed clothing colour too. We chose seat colours over it because four players must be told apart at 640×360, the HUD's teammate blocks and name tags use the same colour, and the soldiers' olive must never be a player's.
- **D4 The olive cap and companion heads are not offered.** `hair_cap` is olive, the soldiers' colour, and two companions wear it. `hair_papo`, `hair_dayana` and `hair_el_chino` are the companions' own (caras-conocidas). The eight pack hairs are offered and numbered: they have no names that would travel.
- **D5 The host spawns it.** The host checks the pinta and spawns the body with it in the spawner's data. The spawner replays that data to every peer and to late joiners, so no extra sync or RPC is needed in the run. A reclaimed body keeps its look. A rematch hears each pinta again in the new join requests.
- **D6 Fixed once the run starts.** `request_pinta` is honoured only in the lobby, and the Ajustes row hides in the run menu (with the name and oficio rows, run-menu D4). A look that changed mid-run would read as a different person to teammates.
- **D7 Saved at every step.** Like the volume row, each step saves at once. There is no "OK", so closing the window never loses a choice.
- **D8 The preview is the game's own drawing.** The window composes with `LookComposer` and draws with the player look's own shader in the first seat's colours, so what is shown is what walks on the island.

## Reference games

- **Shattered Pixel Dungeon** (`reference/shattered-pixel-dungeon`): `windows/WndHeroInfo.java` and `scenes/HeroSelectScene.java` show the hero picked before a run, and armour changes the sprite (`sprites/HeroSprite.java`, `updateArmor`, by tier). Borrowed: the figure is shown beside the choice before the run (D8). Rejected: looks tied to gear; ours is the player's own choice.
- **Brogue CE** (`reference/BrogueCE`): the player is the `@` glyph, with no look to pick. Nothing to borrow.
- **Dungeon Crawl Stone Soup** (`reference/crawl`): `crawl-ref/source/tilereg-doll.cc` (the doll editor), `tiledoll.h` and `tilepick-p.cc` let a tiles player build a "doll" from layered part tiles and save it to `dolls.txt`. Borrowed: a look made of layered parts and stored as a short list of part ids (D1). Rejected: free choice of every layer; the outfit stays the seat's (D3).
- **Don't Starve Together**: the wiki's "Skins" and "Wardrobe" pages describe looks picked per player in the character select and at a wardrobe, seen by everyone on the server and cosmetic only. Borrowed: picked before the run, seen by every peer, drawing only (D5). Rejected: changing looks mid-run at a wardrobe (D6), and unlockables (out of scope).

## Risks

- **The join request's fourth argument.** An older client sends three arguments. The parameter has a default (`""`), so the host reads its look as the seat's. The repo builds host and client from one tree, so both sides change together anyway.
- **Bodies at 640×360.** The man and woman bodies differ by a few pixels. The hair and skin carry most of the difference, which matches the slot looks.
