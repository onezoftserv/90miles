## Why

Things that take a meter down took it without saying so before the key was pressed (`por-que-se-mueve` has the list). The raft costs 120 energy, more than a whole bar. A nest kicked with under 15 energy fills its ring for three seconds and does nothing. A raw crab "a veces" poisons, and by how much is found out afterwards. The lagoon takes half of its drink back 30 seconds later. And a player with no strength at three in the afternoon presses the rest key and reads only that night is five hours away.

## What Changes

- **A prompt says its price**: "Cavar (5 s, Energía -5)", "Esta etapa: Energía -30, Sed -8". The craft list says it too, for what is made there.
- **A harm says how bad**: "A veces veneno (Salud -20 en 30 s)", with its odds on the card. The lagoon says both halves of its drink. The card of fresh food counts down to when it feeds half, not to when it rots.
- **"Not now" says what does help**: standing still under 25 energy, food above it.
- **No press that does nothing in silence**: the nest, a dive with no strength, a job slowed by wet hands.
- **Two repairs**: a treat of the day taken on a full Ánimo is no longer used up by giving nothing, and what a use would do is worked out against the player's real ceilings (a promise, a mourning).

Prices, odds and gains are the ones there were. The first repair gives back only what the card already promised.

## Impact

- Specs: `inventory-hud`, `crafting-inventory`, `survival-meters`.
- Code: `interactable.gd` (`energy_for`), its overrides in `palm.gd`, `buried_cache.gd`, `ground_craft.gd`, `creature_handle.gd` and `nest.gd`; `crafter.gd` (`price_of`), `interact_prompt.gd`, `craft_list.gd`, `effect_line.gd`, `item_card_text.gd`, `drink_spot.gd`, `rest_keeper.gd`, `sleep_lines.gd`, `survival_meters.gd` (`room_for`), `effect_applier.gd`, `use_outcome.gd`.
