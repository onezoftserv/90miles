# suelta-al-caer

## Why

One press instead of a hold (`sin-apretar`) had only been tried by one player on one computer, and nobody had played a whole run with nothing but a gamepad. Two real programs over a clean and a bad line, and whole runs by gamepad events alone, showed what gets in the way:

- A client that drops while dragging a teammate kept hold of them: nobody else could take the downed player.
- The press that means to let go comes a moment late, when the work has just ended by itself, and starts something else: it launched the raft it had just finished building, or cast the line again.
- A line that parted aboard was cast again by the press that was reeling.
- On a stuttering line a client noticed a host that was gone after 50 to 60 s, of the 90 s its place is kept.
- The quick-chat wheel on a gamepad picked whatever phrase the resting mouse lay over whenever the stick was at its centre.
- B on the map opened with its own button led to the run menu, which nobody had asked for.
- A tap on a fire or on one of the raft's jobs said "Mantén [E] apretá.", and both go on by themselves.
- Closing "Ajustes" or "Créditos" on the title left the focus on "Jugar solo", so the next A started a run.

## What Changes

- Whoever goes down, a dropped player included, lets go at once of what their press held.
- After work held by one press ends by itself, a press in the next 0.3 s starts nothing.
- A parted line ends the press that reeled it.
- A client gives a silent host up after 30 s, the same time the host gives a client.
- With a gamepad only the stick points at a quick-chat phrase, and with one press the phrase stays picked 1.5 s after the stick springs back.
- The notice that work is held shows only for work that is.
- The map opened from play closes back to play with B, Esc or "Volver".
- Every page of the title gives the focus back to the button that opened it.
- Two hand-run checks: one press between two programs, and a whole solo run with gamepad events alone.

## Impact

- Specs: `player-movement`, `coop-networking`, `ui-shell`, `inventory-hud`, `build-verification`.
- No rule, time or cost of the game changes. With exactly 1 player, offline: the late press, the parted line, the notice, the map and the title apply; there is no teammate to drag, no host to lose and no quick chat.
