# To mend it, stand over there

## Why
Played as a beginner, alone, in Spanish and in English side by side (2026-12-23), landing on the third cay with a loose raft. The goal reads "Remienda la balsa: 40/100" ("Mend the raft"). Whoever walks up to her and stops in her middle reads "[E] Zarpar en la balsa" ("Set off on the raft") and under it "Así no llegas ni a la esquina" ("Won't even reach the corner"), and nothing says where the mending is. Twice the press that was meant to mend launched the raft that then fell apart at sea. The other way round has been told since `con-algo-en-la-mano`: "Pa' zarpar, párate más al norte."

And a small thing on the same prompt: a paper lying on the sand reads "Recoger Una botella con papeles", "Pick up The songbook", with the capital of its title in the middle of the row.

## What changes
- **The launch says where the mending is.** While the goal is to mend the raft, the launch's prompt adds "Pa' remendar, párate más al sur." ("To mend it, stand farther south."), above what the raft's state says. The launch still answers there: setting off on a loose raft is the player's to choose.
- **A name in the middle of a prompt reads as in a sentence.** What lies on the ground and is named with an article gives up that article's capital: "Recoger una botella con papeles", "Pick up the songbook". "Coco" and the names of people and animals stay as they are.

## Impact
- Specs: `inventory-hud` (one added, one modified).
- Code: `InteractPrompt`, `Habla.inside` (the forks' names use it too), one line of the HUD's text.
