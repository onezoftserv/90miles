## Why

The owner asked for a full pass over the art, "looking at each thing by itself" (2026-12-22). After every window had been looked at, a few small things were left that nobody had drawn:

- A hurt teammate's name over their head was grey on sand, with half a shadow for an outline and a health strip one pixel tall. In a squall or at night, when friends get hurt, it could not be read.
- The wait before a run ("Un momentico, que la isla se está peinando") was a line of text on an empty blue screen, the only screen of the game with no picture.
- What a dead player reads while they watch the others hung over the sea as two bare lines, with the keys as letters lost among the words ("E Señalar F Avisar").
- The same key had two names in Spanish: "Espacio" and "Mayús" on the controls card, "Space" and "Shift" in the run.
- A friend's dare to rock, paper, scissors wrote its three keys as letters among the words, on the notices' own row, over a line that still gave the same key another use.
- "Conexión perdida" stood on a black screen, the only other one with no picture.
- The wait of whoever the coast guard rowed away (`sin-gasolina`) was a bare line over the sea too, and three friends the same way had three arrows with one name under them all (`por-donde-anda`).

## What Changes

- **The name has a dark line around it, and the strip a frame** with two pixels of health that turn orange and red where the player's own Salud row does. The night and the rain do not dim them.
- **The voyage's raft rides over the wait**, on its own bit of sea, a step up and down with the dots.
- **The dead player's two lines stand in a window** on "Mirando a:", with their keys drawn as keys.
- **So does the wait of whoever was rowed away**, over the same line.
- **Friends who go the same way have their first letters**, each under its own arrow.
- **A key has one name** in the whole game.
- **The dare's three hands** stand over the item line with their keys drawn, and nothing else claims those keys.
- **"Conexión perdida" stands over the menus' sea**, and a question's window is as tall as what it says.
- **What a gamepad writes** stands in a field, and its three buttons are drawn as buttons.

## Impact

- Spec: `ui-shell`, `coop-networking`.
- Code: `NameTag`, `LoadWait`, `AnimaControl`, `SuertesRow`, `HudNotice.stand_over`, `InputLabels.NAMED_KEYS` (the controls card's list, moved).
- No new art (the raft is the run summary's), no new text, no rule. When a name shows is the same.
