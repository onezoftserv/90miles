## MODIFIED Requirements

### Requirement: Screens take input first
While the pause menu, the run summary or the host-lost screen is shown, the strip, the use button, the prompt, the crafting list and the sign note SHALL ignore input, and they hide once the local body is gone. While the crafting list or a sign note is open, interact acts on it only, the player's intent carries no interact press, and the use button does nothing. The same holds for every window of the HUD that takes interact (a talk, a trade, a choice, a set piece, the locker, the night sky, the dominoes): when one opens as another closes, or two are open at once, the interact press and the use button stay held until the last has closed and interact is released. The pause button first closes an open list or note; in solo it pauses only on the next press, and in co-op it does nothing else.

#### Scenario: Paused
- **GIVEN** a solo player with the pause menu open
- **WHEN** they press 3 and F
- **THEN** the selection does not change and nothing is used

#### Scenario: Run summary
- **GIVEN** a solo player whose crossing ended and whose run summary shows
- **WHEN** they press 3, F and E
- **THEN** nothing changes and no request is sent

#### Scenario: Host lost
- **GIVEN** a client whose host went away
- **WHEN** the host-lost screen shows
- **THEN** no strip or prompt shows and the HUD reads no freed body

#### Scenario: Interact goes to the list
- **GIVEN** a solo player with the list open and driftwood on the ground within reach
- **WHEN** they press E
- **THEN** the highlighted recipe is chosen and the driftwood stays on the ground

#### Scenario: Use while the list is open
- **GIVEN** a solo player with the list open and a rain cup selected
- **WHEN** they hold F for 1 s
- **THEN** nothing is used and the list stays open

#### Scenario: Esc closes before it pauses
- **GIVEN** a solo player with the crafting list open
- **WHEN** they press Esc once, then again
- **THEN** the first press closes the list and does not pause, and the second opens the pause menu

#### Scenario: Esc in co-op
- **GIVEN** a host and a client, the client with the crafting list open
- **WHEN** the client presses Esc
- **THEN** the list closes, nothing pauses and no pause menu shows

#### Scenario: Esc closes the note before it pauses
- **GIVEN** a solo player with a sign note open
- **WHEN** they press Esc once, then again
- **THEN** the first press closes the note and does not pause, and the second opens the pause menu

#### Scenario: Use while the note is open
- **GIVEN** a solo player with a sign note open and a rain cup selected
- **WHEN** they hold F for 1 s
- **THEN** nothing is used and the note stays open

#### Scenario: A panel opens as a talk ends
- **GIVEN** a solo player whose talk with a trader opened the trade panel, with driftwood on the ground within reach
- **WHEN** they release interact and press it once
- **THEN** the panel's row is chosen and the driftwood stays on the ground

#### Scenario: A talk answers a choice
- **GIVEN** a solo player who has just picked a row of the choice panel
- **WHEN** the talk that answers is on screen
- **THEN** no interact prompt shows, the intent carries no interact press and F uses nothing

#### Scenario: One of two windows closes
- **GIVEN** a solo player with a choice panel open and a talk over it
- **WHEN** the talk closes and interact is released
- **THEN** interact still acts on the choice panel alone and F uses nothing

#### Scenario: The last window closes
- **GIVEN** a solo player whose only open window closes
- **WHEN** they release interact and press it on driftwood within reach
- **THEN** they pick it up

