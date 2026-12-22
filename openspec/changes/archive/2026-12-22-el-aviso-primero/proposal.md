# el-aviso-primero: a danger's call comes first

## Why
The crossing review (docs/reviews/2026-12-22-crossing-review.md) wrote down every frame of the warning line over 239 crossings the run bot played. Of 156 shark fins, 28 struck with their call never on screen, or there for less than a second and a half; of 79 squalls, 22. The line row shows one message at a time in a fixed order, and the order was wrong: the Gulf Stream's opening, the Strait's pages, the cutter's opening and a sargassum mat that floated by all came before "¡Amárrate, que ahí viene!". A raft launched under a running squall is hit 10 s later, and those 10 s were spent reading about the current.

Three smaller things made the same line hard to use. It stayed 3 s and left, even with the rider still loose and the squall 7 s away. "¡Aleta! Por la izquierda." never said what to do about a fin. And sunstroke, which mostly comes at sea, blurred the line itself.

## What Changes
- Dangers called and not landed yet have the row before everything else. The newest call has it for its 3 s, then the one that lands soonest.
- A call that asks something stays until it is done or it lands: tied down for the squall, holding on for the swell, the fin shooed.
- The crossing's opening pages wait for the dangers and are then read whole.
- The fin's line says what to do.
- The libreta's page and the spoken needs wait for any danger called, as they did for the cutter.
- The sunstroke blur leaves the crossing's strip and line sharp.

## Impact
- `crossing_hud.gd`, `crossing_cutter.gd`, `crossing_swell.gd`, `crossing_text.tres`, `meters_hud.gd`, `run_hud.gd`, `libreta_card.gd`.
- Specs: crossing, ui-shell, survival-meters.
- Drawing only: each peer reads what it already has, nothing new is sent, and no difficulty number changes. A warning that can be read does make the sea fairer; the numbers after the change are in the review.
- With exactly 1 player, offline, the same; the tests play it so.
