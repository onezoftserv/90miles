# Design: la-cuera

## Decisions

- **What a coral cut is.** A prick from a hazard on the ground taken while standing in the water: the urchins and the stingray in the reef shallows. The oyster cut on the dogtooth rock is a cut on the hands (the gloves already answer it), so the wetsuit does not touch it.
- **Half the damage, not the bleeding.** The modifier names damage. The bleeding a cut starts is a status with its own time, which sábila answers; halving it too would make the wetsuit a second cure.
- **Read where the damage is dealt.** `StaticHazard._prick` is the one place a ground hazard harms a player, so the factor sits there, through `Equipo.factor` like every other worn modifier.

## Reference games

- DCSS: armour that reduces one kind of damage (`player_res_*`, the `ego` resistances on body armour). Borrowed: a worn item that softens one source of harm only.
- Brogue CE: armour as flat reduction for every hit (`armorValueIfUnenchanted`). Rejected: the wetsuit is no armour; it guards against the reef only.
- Shattered Pixel Dungeon: armour glyphs that react to one kind of damage (`Glyph.proc`). Same idea as DCSS.
- Don't Starve Together (wiki page "Armor"): armour that absorbs a share of damage. Borrowed only as the idea of a share taken off; nothing else.
