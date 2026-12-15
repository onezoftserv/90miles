# Design: efecto-entero

## Decisions

- **Stacking.** Two drain multipliers on one meter keep the stronger and the longer, not the product: two manchineels are a worse day, not ×4 thirst. It follows `quemao`'s rule for two sources of one status (the longer time stands).
- **Which meters.** Thirst and hunger read it, the two meters with a steady drain. Heat, energy and morale have rules of their own; no item asks for them.
- **Roll groups.** Weights are the effects' `chance`; their rest is "nothing". A grouped status effect does not roll its chance a second time in `_apply_status`. The same `EffectApplier.roll` hook the tests already use for animo-tiers drives the dice.
- **Limits.** Item `limit`s stay unread on uses: no item sets one today, and the sightings already read theirs through `RunRecord`. Recorded, not built.
- **The fire refusal.** Only `LIT_FIRE_NEARBY` gets its own line; other conditions keep their lines.

## Reference games

- Shattered Pixel Dungeon: unidentified potions and seeds have one random outcome from a weighted table (`Generator`, `Potion` random effects). Borrowed: one weighted roll per use.
- Brogue CE: mushrooms and potions of hallucination (`hallucinate`) and "potion of darkness"; malevolent outcomes weighted with good ones in `itemTable` frequencies. Borrowed: good and bad outcomes in one table.
- DCSS: `mutagenic` and chunk effects with probabilities. Not borrowed beyond the idea.
- Don't Starve Together (wiki pages "Mushrooms", "Durian"): food with mixed effects on meters. Ideas only; DST's foods are deterministic, ours roll.
