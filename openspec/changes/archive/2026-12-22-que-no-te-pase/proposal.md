## Why

Being killed should read as the player's own mistake, one they can put right. The review of the threats on land (2026-12-22) found that every creature carries written advice on how to meet it (`hint_es`, `hint_en`), and that the game shows it nowhere. The summary has had an empty tip line since `endings-progression`; nothing ever filled it. And of all the creatures only the reef shark and the land crab had a line of their own: a player killed by the red crabs, the dogs or the crocodile read "Nadie sabe bien de qué fue" under the killer's name.

## What Changes

- Each death on the summary says what to do about it next time, once a cause.
- The creatures that kill most get their own one-liners, and any other creature gets a line that knows it was a creature.

## Impact

- Specs: `endings-progression`.
- Code: `death_lines.gd`, `run_summary.gd`, `summary_row.gd`, `dialogue_data.gd` (one kind), `death_tips.tres` (new), `death_one_liners.tres`. No number of the game changes.
