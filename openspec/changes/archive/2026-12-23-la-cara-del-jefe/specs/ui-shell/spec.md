## ADDED Requirements

### Requirement: A boss's window
A bodied boss's bar and the hurricane's SHALL be drawn in one kind of window of the HUD's kit: a picture in its corner, the name, the bar and one line. The picture SHALL be the boss's own, named in its data, and SHALL show whether it is calm, about to hurt or out of the fight; while a boss is about to hurt, the window's edge SHALL be red. A boss that changes below a share of its health SHALL have a mark on its bar there. The hurricane's picture SHALL show whether the sea is coming up, and its bar, which is time and not health, SHALL not have the colour of health. The window SHALL be as wide from the first as the longest line it may say in the session's language, clear of the meters' window and the teammates'. Any health above none lights at least one pixel. Drawing only; the same with exactly 1 player, offline.

#### Scenario: Solo, el tigre strikes
- **GIVEN** a 1-player run on the shipwreck reef, offline, with the player near el Tigre
- **WHEN** she raises her fin to strike
- **THEN** her window shows her with her mouth open and its edge turns red, and both go back as the blow ends

#### Scenario: Furious
- **GIVEN** el Tigre under half her health, past the mark on her bar
- **WHEN** she is not striking
- **THEN** the line says she is furious in the warning colour, and the window's edge stays as it was

#### Scenario: Solo in the hurricane
- **GIVEN** a 1-player run on the storm key, offline, while it blows
- **WHEN** the sea stops coming up
- **THEN** the picture goes from a sea over the palm to a beach, and the bar goes on emptying in blue

### Requirement: A mark's words stay off what is being said
The words of a teammate's mark on a spot in view SHALL stand over the spot, else under it, else to one side, wherever they cover no bubble of the local player and no window of the HUD.

#### Scenario: The player is talking
- **GIVEN** a teammate's mark on a coil of rope just behind the local player's bubble
- **WHEN** the mark is drawn
- **THEN** its words stand under the rope, and the bubble is read whole
