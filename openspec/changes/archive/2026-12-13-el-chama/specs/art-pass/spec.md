# Spec Delta

## ADDED Requirements

### Requirement: Yunior is drawn as a boy
Yunior SHALL be drawn on a boy's figure: his head 3 px lower than a grown figure's in the walk and swim frames, over the same feet and footprint, shorter in every pose, with every made cell following the boy's pose rules. Each look part SHALL name the figure it is drawn for, and a part drawn for another figure than its body's SHALL be reported. No other look and no lobby choice wears the boy's parts. Drawing only.

#### Scenario: Yunior on his cay, solo
- **GIVEN** one offline player on the coast cay where Yunior hides
- **WHEN** his figure is drawn and the player talks to him
- **THEN** his frame is drawn on the boy's body, its head 3 px lower than the grown body's over the same feet, and the talk panel's portrait is the same frame

#### Scenario: Every pose by the boy's rules
- **WHEN** a part drawn for the boy's figure is built or checked
- **THEN** each crouch, swim, downed and dead cell equals its walk cell under the boy's rules, and the grown rules give a different sheet

#### Scenario: The boy is the grown figure shrunk
- **WHEN** a boy part is compared with the grown part it comes from
- **THEN** each walk frame is the grown frame with three torso rows taken out, one row higher on a raised frame, and its feet rows are unchanged

#### Scenario: A part on the wrong figure
- **WHEN** a look puts a grown part on the boy's body, or a boy part on a grown body
- **THEN** the composed look lists the mismatch among its fallbacks

#### Scenario: The recipe rebuilds the boy
- **WHEN** the companions tool runs from its recipe with no pack present
- **THEN** it writes the boy's body, his outfit and his head byte for byte
