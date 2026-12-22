# mira-pa-lla: pointing for the party

## Why

There is no voice chat in the game, and players without one cannot point things out:

- The quick-chat wheel has eight phrases and no place. "¡Comida aquí!" does not say where.
- A phrase shows only as a bubble over its speaker. When the speaker is out of view, "¡Ayuda!" is seen by nobody.
- A dead player can point (Ánima). A living one cannot.

## What Changes

- A quick press of the quick-chat button points. Everybody ashore sees four corners round the spot in the pointer's colour, and a plate that names what lies there: "Papo: ¡Mira! Coco". Out of view, the plate stands at the edge with an arrow. Holding the button opens the wheel as before.
- A phrase said out of view shows the same way at the edge.
- A downed player can point too, so they can show where they lie or what is coming.
- The controls card and a line under the wheel say so. The wheel is wider: "¡Comida aquí!" and "¡Pa'llá no!" ran out of its window.

## Impact

- Specs: coop-networking, ui-shell.
- Code: `PartyMark`, `PartyMarks` (new), `CoopSession`, `QuickChatWheel`, `RunHud`, `ControlsCard`, texts.
- Ashore only. No difficulty number, creature or item changes.
- Solo: no marks and nothing sent.
