# quien-es-quien: who is who on "Lo visto"

## Why
"Lo visto" says "Gente conocida: 4 de 25" and nothing more: not who the four are, nor where to look for the others. Yet who each person is has been written for everybody since the first of them (`NpcData.description_es/en`), in both languages, and no screen ever showed it (found by `lo-nunca-leido`). The cays and the ways off already say what they are and where to look for them. The people, whom the game is about, did not.

## What changes
- A third list on "Lo visto", under the ways off: the people who remember you from one run to the next, in the order the journey may bring them.
- **Somebody met** shows their face in the row and, at the right, their whole figure, who they are, in how many runs you have met, and in how many they landed with you.
- **Somebody not met** is "¿?" and a dark shape, with the cay where there may be somebody you do not know, the mile, and a clue in the manner of the ways off: "Si una mata te hace shhh, agáchate y contéstale bajito."
- What was written of eleven people was read against the game of today and mended: a card must hold for whoever met them once, on any of their cays, and it does not tell what they keep for later (why Caridad was thrown out of the academy, why Rosita's family stayed).
- The summary's prize for people met for the first time shows the face of the first.

## Impact
- Specs: `endings-progression` (who is who), `ui-shell` (the page, its pictures, the prize).
- Code: `LoVisto.people`, `Sight`, `LoVistoPage`, `SightPicture`, `VitrinaArt`, `RunPrize.people`; two fields in `NpcData`.
- Data: a clue for 25 people, eleven descriptions mended, one sheet of figures made from the looks the game already has.
- Nothing in a run changes, and nothing is sent or saved.
