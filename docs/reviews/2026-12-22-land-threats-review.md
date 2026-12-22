# Threats on land review, 2026-12-22

The questions: can a player see each threat coming, understand what it does, and choose between fighting, fleeing and hiding, or is one answer always best? Do weapons differ? Does being caught or killed read as the player's own mistake? Method: every brain, tell and line of the creatures and the coast guard read; an arena of 14 creature setups met seven ways (standing, walking, running, creeping, stepping back at the tell, fighting, and fighting while stepping back) with bare hands and each weapon; and the causes of death in 549 earlier bot runs.

## Findings, worst first

| # | What happens | Fix |
| --- | --- | --- |
| 1 | Killed, a player is never told what they could have done. Every creature has written advice on how to meet it, and no screen showed it; the summary's tip line had been empty since it was built | `que-no-te-pase` |
| 2 | The guard answers seven different mistakes with the same two lines, and the capture scene never says which it was. Caught by their own smoke, a player reads bad luck | `por-que-vinieron` |
| 3 | A blow on a creature that has not seen you does three times the damage, five with a knife or a broken bottle. It is what sets the weapons apart and makes hiding an attack, and it was told nowhere. A weapon's card did not say it was a weapon | `sin-que-te-vea` |
| 4 | Of the creatures only the reef shark and the land crab had a death line of their own. The red crabs, which kill most on land, read "Nadie sabe bien de qué fue" under their own name | `que-no-te-pase` |

## What holds up

- **The tells work.** Stepping back when a crab, the boa, a rat or the crocodile winds up avoids every hit. The scorpion has none on purpose: the loose stone is the warning.
- **There is no one best answer.** Walking away is free from the crabs, the boa, the rats and the crocodile. From the dogs it is the worst: walking, running or stepping back cost 12 to 72 of health, and hitting the one that crouches to spring cost none. Six red crabs are beaten without a scratch by hitting and stepping back. The guard cannot be fought, only lost from sight. Standing still is always worst.
- **A sight line names each creature the first time**, and watching it fills its page of the libreta.
- **Deaths on land are few.** Red crabs 11, land crabs 8, dogs 4 of 420 novice runs; one red crab death in 129 attentive ones. Thirst and drowning are far ahead.

## For the difficulty owner

Not changed here, because it moves numbers.

- **The machete beats the knife at everything**, ambush included (60 against 50), with the same reach and speed, and it lasts half as long again. The knife's five times is not enough to be a reason to draw it.
- **Grandpa's knife is no short blade.** It gets three times from ambush, where the kitchen knife gets five.
- **Standing by the boa costs 80 of 100** before a lone player who does nothing gets free.

Log and script: `land-threats-2026-12-22/` in the project's files.
