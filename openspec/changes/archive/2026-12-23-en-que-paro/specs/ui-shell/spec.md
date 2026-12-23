## ADDED Requirements

### Requirement: The look of the run's end
The run summary SHALL draw the journey as one painted strip from Cuba to Florida, to scale, with an island at each stop's mile, shown whole once the run's raft has reached it on the strip and as a far shape before that. Each total SHALL have its own picture before it, and each line under "Para el próximo viaje" the mark of what it speaks of. Each player's row SHALL show that player's own head, in the look they played with, lit when they lived and dark when they died, and at its end a picture of what they died of: the animal itself, or the cause's own picture for what is no animal. A player removed from the run shows a shadow. The window SHALL stay whole inside the 640×360 view whatever it holds: the list scrolls. Drawing only: nothing is sent, saved or changed. The same with exactly 1 player, offline.

#### Scenario: Solo, taken by a shark on island 5
- **GIVEN** exactly 1 player, offline, whose run ended at mile 52 by a reef shark
- **WHEN** the summary shows and the raft has sailed
- **THEN** the first five islands are whole and the sixth is a far shape, their own head stands dark beside "Murió (Tiburón de arrecife)", and the shark is at the row's end

#### Scenario: Four players and everything to tell
- **GIVEN** a party of four with companions, texts and prizes to count
- **WHEN** the summary shows
- **THEN** the window is whole on the screen, its buttons included, and the list scrolls
