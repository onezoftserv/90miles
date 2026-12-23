# Proposal: se-ve-el-cambio

## Why
The owner, playing main on 2026-12-23: "changin the gender is broken if you go back and fort". Their log had no error, and their settings held "body_man:2:hair_0": there and back. Played again in two real windows, with the mouse, the keys, a stick, alone and as a guest, *Tu pinta* had four faults:

1. **Nothing changed.** The row said "Mujer" and the figure stayed as it was. The two bodies wear the same clothes, which cover everything but two pixels of eyelash.
2. **The figure fell.** It was placed before the window had its size, so the first change dropped it 25 px.
3. **One push of a controller's stick changed the body seven times.** A stick reports a press with every move past its dead zone.
4. **A guest saw somebody else.** The window always opened on the first seat's man in blue, also for the player who stands in the lobby as a woman in red, and no number of changes brought her back.
5. **The coast guard's card showed somebody else too.** In a capture the player's own lines stood beside the seat's usual man, whoever they had picked (found reading the first fix).

## What Changes
- A woman wears the same clothes in her own cut: the same T-shirt over a denim skirt. Seats 2 and 4 wear it too.
- Changing the body brings the hair that body usually has, unless the player picked theirs. Going back gives back the one it had, also when the window was closed in between.
- The figure stands in its place from the start.
- One push of the stick is one change.
- In the lobby the window shows the player's own seat, in its colour, and follows it when somebody leaves.
- The portrait of a player's own line in a capture is the look they picked.

## Capabilities

### Modified Capabilities
- `ui-shell`: "Tu pinta".
- `art-pass`: "A picked look".
- `guardacostas-stealth`: "Capture staging".

## Impact
One new outfit sheet, cut by `tools/art/companions.py` (`outfit_tee_saya`); `Pinta`, `PintaScreen`, `LobbyScreen`, `ScenePanel`, one unsaved field of `GameSettings` and one line of `GameShell`; two seat looks; tests. What is saved and what is sent between players is the same, so copies with and without this play together, each drawing its own clothes. Drawing only. Solo: the first three faults and their fixes are all a lone player's.
