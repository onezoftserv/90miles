## MODIFIED Requirements

### Requirement: A boss's bar arrives
The window of a boss's bar and the hurricane's SHALL grow from its middle to its whole width in 0.2 s, and then show its picture, its bar and its words. What a blow took SHALL stay in cream on the bar for 0.4 s and drain over 0.5 s; the hurricane's bar is time and takes no blow. Its picture SHALL step back 2 px at a blow, and 2 px forward as the boss opens its jaws, and be back in its place within 0.15 s. When a boss becomes enraged its window SHALL shake 1 px for 0.3 s; any other new line under a bar pops. A window that goes, because its boss is far, or slain, or the hurricane has passed, SHALL thin out in 0.3 s; after a last blow it first shows what that blow took, with the picture of a boss out of the fight and no line. Until the stroke of that last blow is seen to land (art-pass "A swing, then its blow") the window SHALL stand as it was. The bar's filled part SHALL be the true share from the first frame. With "Reducir destellos" on nothing shakes. Each peer draws it from the state it holds. Solo the same.

#### Scenario: Solo, the tiger shark comes near
- **GIVEN** a solo player, offline, on a cay the tiger shark circles
- **WHEN** it comes within 18 tiles
- **THEN** its window grows from the middle and then shows its picture, its name and what it does

#### Scenario: Solo, the last blow
- **GIVEN** a solo player, offline, and a boss with 10 points of health left
- **WHEN** a blow kills it
- **THEN** its bar shows the lost part in cream, thins out and is gone within a second, and leaves nothing behind

#### Scenario: Solo, the bar does not tell first
- **GIVEN** a solo player, offline, who swings at a boss with its last health
- **WHEN** the arm is still drawn back
- **THEN** the bar, its picture and its line are as they were, and the bar empties as the stroke lands
