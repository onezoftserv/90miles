## Why

The owner asked for a full pass over the art, each thing by itself (2026-12-22). For everything that moves, 112 findings were recorded from the running game. On the HUD, some pieces already answer: the health bar holds and drains what was lost, a refusal line pops and fades, a slot that gains hops. The rest changed in one frame. The most urgent words of the game, "¡Piedra al frente! ¡Rema pa' la derecha!", came up as plain as any news. The raft, which is the health bar of the sea, lost 40 points with no sign but the number. The prompt jumped 50 px at the start and the end of every hold, over the "-5 Energía" it had cost. Papers, notes, panels, goals, nightfall and a boss's bar were there or not there.

## What Changes

- **A called danger is marked.** Its line slides in under a red edge, and a red flag with three walking chevrons stands at the end on the side to row, faster in the last moments.
- **The raft's bar takes a blow** as the body's bar does: the lost part held and drained, a short shake; a repair and a new fitting show too.
- **The prompt walks** to its new place, a finished hold ends on a bright ring and one let go drains, the speech bubble gives way at a walk, and what a press cost floats clear of the prompt.
- **Paper slides** in and out: the libreta's card, the note, a sign.
- **A new goal, nightfall and dawn are felt**: the row pops and takes a colour for a moment, and the day's number turns.
- **Panels come from the side they hang on**, and close at once as before.
- **A refused item shakes and a spent one dips.**
- **A boss's bar arrives**, takes its blows, shakes when the boss is enraged and thins out after the last one. The hurricane's bar comes and goes the same way.
- **An arrow that comes up nudges** the way it points, and a status that begins hops.
- At rest nothing moves, one change has one motion, and nothing repeats for something that did not change.

## Impact

- Specs: ui-shell ("What changes on the screen says so", "Paper slides in and out", "The raft's bar takes a blow", "The goal and the hour are felt", "Panels come from their side", "A boss's bar arrives", "An arrow that comes up nudges", "A status that begins hops" added; "Raft chip", "A new day stands out in the clock row" modified), inventory-hud ("The prompt walks to its place", "A hold ends with a finish", "A refused item shakes and a spent one dips" added), crossing ("A called danger is marked" added).
- Code: new small files in `game/scripts/ui` (`HudPop`, `HudTint`, `HudGhost`, `HudShade`, `LossTrail`, `DangerMark`, `ChipCue`, `PromptMotion`, `RingFinish`, `DigitRoll`, `BigBarCue`) and a few lines in each HUD piece where the thing changes.
- Drawing only: no rect, size, font, text, reading time or input changes, and nothing is sent.
