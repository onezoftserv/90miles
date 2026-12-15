# Spec Delta

## ADDED Requirements

### Requirement: The scorpion under the stone
The scorpion (`alacran`, `docs/BESTIARY.md` row 33) SHALL be a static hazard that hides: it never moves, and while hidden it is drawn as a loose stone (the tip of its tail shows at the stone's edge for a moment every few seconds). A player on foot (not swimming, not dead) who steps within its reach is stung: 15 damage and 30 energy lost at once (the bestiary's "15 dmg + energy −30"). Tire sandals do not stop it, and neither does crouching. On a sting the scorpion comes out, drawn with its tail up, for 15 s, during which it does not sting the same player again; then it hides under its stone again and may sting anyone who steps on it. A blow that leaves it alive also brings it out for 15 s: a fist, which strikes a creature that is after nobody three times as hard (9 of its 10 health); at no health left it breaks like any creature, so the second fist breaks it and any blade breaks it at once. The host runs it and every peer draws it hidden or out from its synced state. It stands only round the quarry (island-generation "The quarry"): four to six on rock within 5 tiles of the quarry, at least 4 tiles walked from the landing and clear of one another; the posts are rolled after every other post rule, so no other island's posts move. Its sting is the bestiary's; its "in boots left out" is not built (the game has no boots taken off). Solo alternative: none needed; a lone player strikes the stones before stepping among them, or walks round them.

#### Scenario: Solo, a sting from a stone
- **GIVEN** exactly one offline player on the quarry, barefoot, beside a hidden scorpion
- **WHEN** they step on it
- **THEN** they lose 15 health and 30 energy, and the scorpion is drawn out with its tail up
- **WHEN** they stay on it for 10 s
- **THEN** they are not stung again; 15 s after the sting it is drawn as a stone again

#### Scenario: Sandals do not help
- **GIVEN** a player wearing tire sandals
- **WHEN** they step on a hidden scorpion
- **THEN** they are stung as a barefoot player is

#### Scenario: Solo, two fists
- **GIVEN** exactly one offline player standing a tile from a hidden scorpion
- **WHEN** they punch it once
- **THEN** it is drawn out and has 1 health left
- **WHEN** they punch it again
- **THEN** it breaks and is gone

#### Scenario: Only round the quarry
- **GIVEN** the shipped posts table
- **WHEN** posts are rolled for a standard rocky key and for any other island
- **THEN** no scorpion stands on them, and the other rules' posts are where they were before the scorpion's rule was added
