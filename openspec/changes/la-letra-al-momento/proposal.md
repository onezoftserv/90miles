## Why

Found on a whole run whose player changed the size of the letters every few minutes (seed 9894). A line of news that was up at that moment kept its large letters and took the place of the small ones: "The Gulf Stream can't push you off course now." was written over "Fishing line and hook · [G] Drop" for two and a half seconds. A found note does the same.

## What Changes

- The line of news and the found note on show are written again in the letters just picked, in their place for them. Their time goes on.

## Capabilities

### Modified Capabilities

- `ui-shell`: a rule of its own, "What is on show takes the new letters".

## Impact

`game/scenes/ui/hud_notice.gd`, `note_label.gd`, `run_hud.gd` (`_dress`). Drawing only.
