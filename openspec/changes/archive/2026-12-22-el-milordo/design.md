## Context

The milordo is Special Period sugar water, what a family gave a visitor when there was no coffee (`docs/LORE.md` §3). `docs/ITEMS.md` makes it a hand craft of 1 sugar + 1 rain cup with no station. The crafter runs workbench recipes, ground crafts (structures) and build sites; a recipe with no station and an item output would never show anywhere. The game already has a hand craft that works anywhere: the beach mushroom's first use takes a raw fish from the bag and gives the sleepy bait (`hongo_playa`, fruta-roja). Sugar is found once, in the freighter's galley, a far-band chain.

## Goals / Non-Goals

**Goals:** the sugar and the milordo as `ITEMS.md` gives them; the craft playable anywhere by one player; the galley's sugar laid with its other finds.

**Non-Goals:** the balseros' camps trading sugar (no trader sells it yet; a later trade change can add it); a milordo for a teammate (the doc gives it to the one who drinks); sugar in other recipes.

## Decisions

### D1. The craft is the sugar's use

The sugar carries one use, *Batir*: its condition is a rain cup in the bag, its effects take the cup and give a milordo, and the use spends the sugar. That is the mushroom's pattern, so it costs no crafter code, works with no bench and is refused for the ordinary reasons (a downed player, nothing to stir it into). No `recipes/milordo.tres` is made; `docs/CONTENT_MANIFEST.md` says so beside its recipe list.

### D2. A new verb, not Aplicar

The mushroom's use reads "Aplicar". Stirring sugar into water is no application, and the verb is what the HUD and the item card show, so `UseAction` gets `MIX` (*Batir* / *Stir*), appended to keep every stored action. It needs no handling of its own: a use runs its effects whatever its verb.

### D3. Only a rain cup

The condition names `rain_cup`, so a seawater cup in the bag opens nothing (`ITEMS.md`: "seawater cups cannot make it"). The well's and still's cups do not count either; the doc names the rain cup and a later change can widen it.

### D4. The milordo's numbers

One DRINK use for the drinker only: thirst +20 every time, Ánimo +3 claimed once a day per player, as the grapefruit steak's morale is. No water tag (it fills no recipe that wants water), no hunger, no energy, and no revive. It stacks to 4 and weighs 0.5 like the cup it was. It is made, never found (`spawn_weight` 0); so is the sugar, which only the galley lays.

### D5. The galley

The freighter hull's loot gets one row: 1 to 2 sugars in its `cocina` group, within 4 tiles of the hull, like the pot and the cans. The row comes last, so the earlier rows are laid as before.

## Reference games

- **Project Zomboid**: a mug of water becomes something else from its own menu in the inventory, and sugar is stirred into a drink there too, with no station. Borrowed: a drink made from an item in the bag, anywhere. Rejected: a long list of mixes; here there is one.
- **Don't Starve Together**: items combine only through the crafting menu or a station (the crock pot). Rejected for this: a menu entry or a station for one hand craft, which `ITEMS.md` says needs none.
- **Shattered Pixel Dungeon**: an item's own action (eat, drink, read) is how it is used, and the item card names it. Borrowed: the craft is the sugar's action, and the card's verb says what it does.

## Risks / Trade-offs

- [Rare sugar] The galley is on a far-band chain, offered about two runs in three. → The milordo is a small comfort, not a need; the doc's trade source can add more later.
- [A verb with no handler] `MIX` is a verb only. → It runs through the effects like every use; a test plays it through the shell.
- [Loot dice] A new loot row on the hull may move what the run bot finds on pinned seeds. → The row is last; the pinned seeds are left to CI.
