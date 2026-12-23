## Why

The owner asked for a full pass over the art, "looking at each thing by itself" (2026-12-22). Two windows were still words and a blank:

- "¿Qué oficio llevas?" is the first choice of every run, and it was seven names with five lines of text over a third of a window of empty paper. Nothing showed who a Mecánico is or what he brings.
- "Tu pinta" drew the figure floating on the paper, always from the front, and its rows gave no sign that they go both ways: a mouse could only go on.

## What Changes

- Each oficio has **the place it comes from** beside its words, a small painted scene (a sea at night, a classroom, a workshop, a clinic, a patio, a trench, a meeting hall), and the player's own figure stands in it in the look they picked. A closed oficio shows its place in the dark with nobody in it.
- Each oficio stands in the list with **a tool of its trade**, and what it carries and what only it makes show as their pictures beside the words. The window keeps the height of its longest oficio, so it never jumps going down the list.
- "Tu pinta" has **a mirror**: the figure walks in it and turns round. Each row has an arrow at both ends: a press goes on, a press on the left arrow goes back.
- The lobby's two buttons carry the oficio's tool and a hand mirror.

## Impact

- Specs: `ui-shell`.
- Code: `OficioScreen`, `PintaScreen`, `LobbyScreen`, new `OficioScene` (the picture) and `StepRow` (a button that goes through a list). Data: the backgrounds' `portrait`, which was empty, and a new `icon`.
- Art: `oficio_*.png`, `mark_*.png` and `pinta_mirror.png`, drawn by `tools/art/oficios.py`; `menu_pinta.png` and `step_arrow.png` in the window kit. No outside pack.
- No rule, text, saved value or message changes.
