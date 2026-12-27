# aqui-no

## Why
Everything one can set up was set up by hand, key by key. On the sandbar the king tide is coming to, nearly all of the open sand belongs to the sea, and nothing is built on it. The player with a jug and a sheet in the bag, or a shovel in hand, pressed E there and the game did nothing: no prompt, no sound, no word. The recipe said "on the ground", they were on the ground, and nothing on the screen told them that four steps higher it works.

And two names were left for one key: the bag line reads "Irse a nado" for the binoculars and the same item's card still read "Otear: Ruta: Prismáticos y a nadar". The first page of a manual with two of them read "Otra hoja".

## What Changes
- A press with nothing in reach, by a player who has all that a ground recipe takes, says why it is not made there: water, the tide's sand, a ground it does not take, or something standing too close. The line names the thing.
- The same press with a fishing line, a spear, a net or a snare in hand, away from where it works, says where that is. A Pescador starts with a line in the bag, and nothing on the screen said what to do with it inland.
- A line of two rows is drawn over an open window again. The window had come to lie over its first row, so the reason a choice was refused could be cut in half.
- The item card names a way off the island as the bag line does.
- The manual's line with one page left is true of a first page too.

## Capabilities
### Modified Capabilities
- `crafting-inventory`: the ground says why not, and what is in hand says where.
- `inventory-hud`: the card's word for a way off.
- `ui-shell`: a line of two rows over an open window.

## Impact
`crafter.gd`, `hand_work.gd`, `site_placer.gd`, `interact_prompt.gd`, `run_hud.gd`, `item_card_text.gd`, `hud_notice.gd`, `hud_text.gd`, `hud_text.tres`. Read on the player's own screen from what it already has; nothing new is sent, and where things may be built does not change.
