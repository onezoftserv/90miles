## ADDED Requirements

### Requirement: Speech stays sharp under the sunstroke blur
While the sunstroke blur is on the local player's screen, every speech bubble on screen (a meter voice, a quick-chat phrase, a sign, a loudhailer line), up to eight at once, SHALL be drawn unblurred: the blur leaves the bubble's plate and tail, grown by 1 px, as it is. When the blur is off, or a bubble goes, nothing is cut out. Drawing only; with exactly 1 player, offline, the same.

#### Scenario: A solo player reads the meter voice under sunstroke
- **GIVEN** a solo player, offline, with sunstroke, and a meter voice's bubble over them
- **WHEN** the screen is drawn
- **THEN** the screen is blurred except the bubble's plate and tail, which stay sharp

### Requirement: Every status row has an icon
Each status row in the meters window SHALL show a 7×7 icon beside its word: Insolación's sun and Sangrando's drop from their art files, Mojao's drop, Picao's man o' war, Envenenao's skull and Quemao's flame drawn from pixels in the HUD's outline and the row's own colour. Drawing only; with exactly 1 player, offline, the same.

#### Scenario: Stung, poisoned and burnt
- **GIVEN** a solo player, offline, stung by a man o' war, poisoned by bad food and burnt by the guao
- **WHEN** the meters window is drawn
- **THEN** the Picao, Envenenao and Quemao rows each show their icon in the row's colour
