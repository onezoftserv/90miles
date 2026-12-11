# Proposal: letra-clara

## Why

The owner's hand playtest (2026-12-11) said the text covers the animation and is hard to read. PR #152 moved a working prompt under its target and gave speech a plate; three cases remained, seen in captures of `capture_la_travesia_hud`:

1. The interact prompt for anything within reach (16 px) sits over the local player's face: its bottom is 12 px above the target, and a 10 px line centred there always crosses a 31 px figure standing next to it. At sea, "[E] Amarrarse a la balsa" covered the rider and the sea ahead (TASKS.md already noted it hides hazards).
2. The raft chip cut its words to "Balsa 44/1": eight fittings' pips now share the words' row.
3. A change float ("-42 Ánimo") starts fading on its first frame and is gone in 1 s, so it is half transparent while you read it.

## What Changes

- **The prompt never covers a player's drawn body.** A prompt that would goes over the head of the body it covers, where a prompt over a player sits (above the name tag and the hidden mark), and a small sun-yellow chevron bobs over the target so it stays plain what the prompt names (none where it would land on the body itself, such as a craft at the feet). At sea (a crossing's rescue point) it goes under the rider instead, so the water ahead stays clear. A working prompt keeps #152's place under its target.
- **The raft chip's words get their own row**; the bar and the pips share the row under them (pips 3 px wide, 1 px apart). The chip is 22 px tall instead of 19.
- **The rest hint never stacks under a paper.** The rest overlay's hint strip ("[R] Echar una siesta") lay at y 45, under the libreta's card and the note label, so two windows overlapped; it now steps down under any HUD window on its strip and goes back up when it leaves. `RunHud` joins a `run_huds` group so the overlay, on another layer, finds the HUD of its session.
- **At sea the libreta's card sits low.** It kept the sign note's place at the top, over the water the rocks and debris come down through; its bottom now sits at y 300, over the item card's lines, and the clock and journey rows stay in view.
- **Floats hold, then fade.** Whole (outline included) for their first 60%, then fading; the rise eases out (fast off the head, then still enough to read); 1.4 s instead of 1 s.

## Solo

All three are on the local peer's HUD only. `test_letra_clara.gd` has exactly one player, offline (the crossing prompt with a lone rider).

## Calls made without the owner

1. Over the head, not beside the target: within reach a prompt beside the target still crosses the figure, and over the head is where speech and the name tag already are, so the eye has one place to look. The chevron keeps the link to the target.
2. Under the rider at sea, not over: what matters at sea comes from ahead.
3. 1.4 s, not longer: floats stack and a longer life piles them up when two meters move at once.

## Impact

Drawing only, on each peer's own HUD; nothing in the simulation changes and nothing new is synced.
