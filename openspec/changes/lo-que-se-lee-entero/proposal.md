# lo-que-se-lee-entero: what the game says can be read whole

## Why
Played as a newcomer through the third island, four things the HUD said could not be used:
- Rest pressed at ten in the morning, with the clock reading "Mediodía", answered "No es hora de siesta ni de dormir." Eleven seconds later the siesta was on offer.
- A long hint ended with a page of one word ("tope.") up for six seconds.
- With two boats calling at once, the second call lay over the note I was reading.
- Papo's badge read "Flask's dr".

## What Changes
- A refused rest says when: how long until the siesta, or until night.
- A long line's pages come out about even, broken at a sentence's end when one is near.
- A call window that would still cover something takes the nearest clear height.
- A companion's badge widens to show its need whole. In English, "Flask is empty" and "Needs a full night".

## Impact
- `rest_keeper.gd`, `day_strip.gd`, `route_words.gd`, `call_windows.gd`, `companion_badge.gd`, `companion_badges.gd`, `hud_text.tres`, `companion_badge_tuning.tres`.
- Specs: survival-meters, escape-routes, guardacostas-stealth, ui-shell.
- Drawing and words only: no hour, rate or rule changes.
