# Design

## D1. The work at the bench
A small window at the player's feet with the recipe's name, a bar and its percentage, for the maker only. The sheet that fills on the bench (las-manos-en-la-obra) stays: it shows everyone what is being made; this says to the one who makes it that it goes on, and for how long. When the work ends with its maker out of the bench's reach, the notice row says it was left. It reads `BodyTask`, so a guest sees the same as the host.

Rejected: keeping the half-done work for later (a rule change, and it would make leaving free).

## D2. The bench's width, and the sign beside it
`Interactable.half_width_px` is how far to each side of its middle a thing still counts as itself; the bench has 16 px. A sign within reach of a bench yields 12 px (`yields_px`): between the two, the bench wins unless the player is plainly at the sign. The host picks for each player and the prompt picks on its own, so the rule reads only places, never what this player has read.

## D3. Where a site goes
The cells the bench's picture hides come last, after free cells a step farther (2 tiles). The player's own cell stays the first choice, so the next press goes into the new site. Tried and left out: also avoiding the cell behind a sign. It moved the site off the player's own cell, and the flames show above the board anyway.

## D4. A fire underfoot
A fire a player stands on is drawn over them. Rejected: laying it one tile off, since the spec and the picker both rely on the cell underfoot.

## D5. A tap is a question
The card's own tap is `la-primera-pagina`'s, which mended it first. A tap on the button that sets things down says to hold it.

## D6. Reference games
- Shattered Pixel Dungeon: the volume is `OptionSlider`, pressed or dragged anywhere along it. Borrowed for the volume bar.
- DCSS: a long action that something breaks off says so (`stop_delay` and `interrupt_activity` in `delay.cc`). Borrowed: leaving the bench is said.
- Brogue CE: nothing here is made over time. Nothing to borrow.
- Don't Starve Together (wiki: Crafting, Fishing Rod): crafting takes a moment and moving breaks it off, in plain sight; fishing is a line and a float in the water. The first is borrowed as "seen and said"; the second main already draws.
