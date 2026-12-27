## Why

A night asleep is the best healer in the game, and it eats 15 to 25 Hambre, about 15 Sed and, in the dark, up to 25 Ánimo. All of it happens behind closed eyes at twenty times the pace, with only the energy on show (`el-sueno-cunde`). One got up with five bars somewhere else and no word about any of them.

## What Changes

- **On waking each bar says what the rest did to it**: "+31", "-13", "-8 a oscuras", for nine seconds.
- **A hurt sleeper sees their Salud rise** beside their energy, and why when it does not: too hungry to mend, starving, or under a cloud of mosquitoes. The arrows follow what the bars really do.
- **The offer says all of it**: "[R] Acostarte a dormir (Energía +60, Salud +30, Ánimo -25 a oscuras)". A fire that lasts the night takes the last one off.
- **Small things that belong with them**: the sleep key is on the "Cómo se juega" page; a fall in Ánimo says what lifts it, ashore; mosquitoes and sand flies say what drives them off when they are first seen, and the small fire that it keeps one company.

What a rest gives and takes is what it was.

## Impact

- Specs: `ui-shell`, `survival-meters`, `libreta`.
- Code: new `waking_bill.gd` and `health_bar.tscn`; `meters_hud.gd`, `rest_overlay.gd`, `rest_keeper.gd`, `sleep_lines.gd`, `animo_tier.gd` with its tuning, `run_hud.gd`, `libreta_keeper.gd`, `hud_text.tres`, two creatures and a recipe.
