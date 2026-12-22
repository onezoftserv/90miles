## MODIFIED Requirements

### Requirement: Companion badges
The run HUD SHALL show one badge for each NPC travelling with the party, up to the tuning's limit, stacked in the left column under the raft chip (under the meters window while there is no chip) at the meters window's width, wider only when its need would not show whole, and never past the notes' column. A badge SHALL be a HUD window of the window kit showing the companion's name, a health bar over a row that holds a thirst bar and a hunger bar side by side (thirst on the left half, hunger on the right, on the Sed and Hambre ramps' base colours), and the one line of what they need now. A companion with no meters shows no bars; one who is gone shows the name greyed and the tuning's line, with no bars and no count. With no companion the badges are hidden. The badges SHALL hide while a screen is over the run, SHALL lie inside the 640×360 view, SHALL NOT overlap the meters window, the raft chip, the clock, the notice row or the inventory strip, and SHALL be kept clear of by the interact prompt as any HUD window. They SHALL read what this peer holds and write nothing. A solo player's HUD shows them the same.

#### Scenario: One companion, solo
- **GIVEN** one offline player and an NPC travelling with them at full health, thirst and hunger
- **WHEN** the HUD refreshes
- **THEN** one badge shows the NPC's name, three full bars and no need

#### Scenario: A thirsty companion
- **GIVEN** a companion whose thirst is at or under the tuning's line
- **WHEN** the HUD refreshes
- **THEN** the badge's need reads "Tiene sed" in the need colour

#### Scenario: A hungry companion
- **GIVEN** a companion at full thirst whose hunger is at or under the tuning's hunger line
- **WHEN** the HUD refreshes
- **THEN** the badge's need reads "Tiene hambre" and its hunger bar is under a third full

#### Scenario: More than the budget
- **GIVEN** four NPCs travelling with the party and a limit of three
- **WHEN** the HUD refreshes
- **THEN** three badges show, one under the other, clear of every other window

#### Scenario: Nobody travels with the party
- **GIVEN** a run with no companion
- **WHEN** the HUD refreshes
- **THEN** no badge shows

#### Scenario: A companion's node is freed
- **GIVEN** a badge on show
- **WHEN** the companion's node, or the whole session, is freed
- **THEN** the badge goes at the next refresh and nothing errors

#### Scenario: A long need shows whole
- **GIVEN** one offline player with a companion who needs a full night
- **WHEN** the HUD refreshes
- **THEN** the badge is wide enough to show "Necesita una noche" beside the bars
