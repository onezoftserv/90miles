# Proposal: la-orilla

## Why

The first-time player review (primera-vez, project memory `newcomer-review`) left five findings. Looking closer at "dead time adrift" showed it is worse than dead time: a swimmer who runs dry floats, and a float only gets its breath back with hands off the controls ("A float keeps its breather": a stroke ends it). A newcomer holds the arrows to swim home, so energy never comes back: in the review's capture the player sat at sea at 0 energy for three minutes and would have stayed until thirst killed them. Nothing said why, and nothing said swimming costs energy at all (3 a second; walking costs none).

## What Changes

- **Winded in the water.** A body that runs dry in the water on an island is winded: it floats on the current with its strokes ignored and gets its breath back at `winded_energy_per_s` (1.5 a second, after the breather's 5 s wait) until it reaches the breather's cap (25), then swims again. About 22 s from empty to 25, which is about 25 tiles of swimming. Land ends it at once. A crossing keeps its own swim (not winded there).
- **Two spoken lines** in the meter voices' dialogue, through the same bubble: the first time a player swims in a run ("Nadar cansa. Aquí afuera no hay dónde coger aire.") and when they become winded ("No doy ni una brazá más. Floto un rato y cojo aire."), once per winding.
- **The first-launch name box** darkens the title behind it more (40% to 60% shade), so it reads as a window over the menu, not a box dropped on it.
- **Decided, not built** (reasons in design.md): no drink spots on the reefs; islands 3-5 keep their length.

## Solo

All of it works with exactly 1 player, offline. `test_la_orilla.gd`: holding the arrows dry in the water still gets the breath back and swims again; land ends winding; the water lines are said once each; the lines are in the dialogue. `test_el_respiro.gd`'s float case re-pinned (the winded rate, strokes ignored until the cap).

## Capabilities

- Modified: `player-movement` (MODIFIED "Swimming"), `survival-meters` (MODIFIED "A float keeps its breather"), `ui-shell` (ADDED "Spoken water lines").

## Impact

- `scenes/player/player.gd` (`winded`, `_update_winded`, the step intent and the meter context), `scripts/components/meter_context.gd`, `survival_tuning.gd` / `.tres` (`winded_energy_per_s` 1.5), `survival_meters.gd` (`_breathe` rate), `scenes/ui/meter_voices.gd` (`_water_key`), `resources/dialogue/meter_voices.tres` (two states, four lines), `scenes/shell/name_prompt.tscn`.
