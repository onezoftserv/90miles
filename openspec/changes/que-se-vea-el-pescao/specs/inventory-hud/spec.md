## MODIFIED Requirements

### Requirement: The prompt never covers a player
An interact prompt SHALL NOT be drawn over the drawn body of any player of the run (from the top of the head to the feet line). A prompt whose place over its target would cover a body SHALL go over that body's head, above its name tag and hidden mark, or, for a crossing's rescue point read by whoever is in the water, under that body, and a small sun-yellow chevron SHALL then mark the target, unless it would land on the words of a speech bubble. Ashore it SHALL give way to what lies on a fire as it does to a body: a prompt whose place would cover the sticks or the pot with something on them, or those of the fire it offers to put something on, SHALL go over them, and over each player and each other fire's sticks or pot that it would cover there, or under them and the local player where a window of the HUD or the edge of the screen leaves no room up there. The chevron SHALL mark the target then as well, but not on what cooks: what hangs on the bar, and the pot. Whoever rides a vessel at sea, loose or tied down, reads every job aboard in one place, whatever the job and wherever on the deck it is: in the middle, under the drawn hull, with the chevron over the job unless it would land on a rider or on the words of a speech bubble. While the stern line is out, a fish on it or none, that place is at the same height with its right edge 16 px west of the line, for every job, so the float, the fight and the fish that comes out of the water are seen. Where it would lie on a player who swims there, as they are drawn, it goes right under them, and back once there is room again: to cover no player goes before keeping one place. A prompt shown while the local player works keeps its place under its target, but where it would lie on that player it goes under their feet.

#### Scenario: Wood at the feet
- **WHEN** the local player stands by a piece of wood and its prompt shows
- **THEN** the prompt is above the player's head and a chevron marks the wood

#### Scenario: At sea
- **WHEN** a lone rider on the raft is offered "Amarrarse a la balsa"
- **THEN** the prompt is under the raft, clear of the body and the sea ahead

#### Scenario: Solo at sea, from one job to the next
- **GIVEN** a solo rider who walks the deck from the ropes to the sail and to a leak
- **WHEN** each is offered in turn
- **THEN** each prompt is in the same place under the raft, and the chevron is over the job it names

#### Scenario: Solo, tied down in a squall
- **GIVEN** a solo rider tied down, the sail still up and a squall warned
- **WHEN** they are offered "Soltarse de la balsa", and to take the sail in from where they are
- **THEN** both prompts are in that same place under the raft, and none over their head on the sea ahead

#### Scenario: Solo, a fish on the stern line
- **GIVEN** a solo rider who has cast the stern line
- **WHEN** a fish bites, they bring it in and it is landed
- **THEN** no prompt lies on the float at any moment, nor where the fish leaves the water, in either size of letter, and the prompts stand in one place beside the line all the while

#### Scenario: A friend astern
- **GIVEN** a rider aboard who is offered "Amarrarse a la balsa" and a friend who swims off behind the raft
- **WHEN** the friend passes where the prompt stands
- **THEN** the prompt is under the friend and never on them, and goes back to its place once, when they are past it

#### Scenario: Solo, work at the feet
- **GIVEN** a solo player who mends the raft standing under it in the picture
- **WHEN** they hold interact
- **THEN** the plate is under their feet, and no part of it on their body

#### Scenario: Solo
- **WHEN** one player offline reaches anything that shows a prompt
- **THEN** the prompt does not cover that player's body

#### Scenario: Solo, a thought over the job
- **GIVEN** a solo rider whose speech bubble lies over the job they are offered
- **WHEN** the prompt names it under the raft
- **THEN** no chevron is drawn on the words, and it is over the job again once they are gone

#### Scenario: Solo, a fish on the fire from below
- **GIVEN** a solo player who stands right below a lit fire with raw fish in hand
- **WHEN** the prompt offers to put one on, and offers the next while the first roasts
- **THEN** it stands over the sticks both times and does not move between them, clear of the fish and of the player

#### Scenario: Solo, wood right below the fire
- **GIVEN** a solo player, a fish on a lit fire and a piece of wood less than a tile below it
- **WHEN** they walk up to the wood from below
- **THEN** the words that offer it stand over the fish, and the chevron marks the wood all the way until it would be on their own head

#### Scenario: Solo, two fires side by side
- **GIVEN** a solo player who stands right below a fire with a fish on it, and a pot on another fire two tiles to the side and one up
- **WHEN** the prompt offers to take the fish and they walk the last steps up to it
- **THEN** it stands over the fish and the pot all the while, and never drops under their feet

### Requirement: A fire underfoot is seen
A fire a player stands on SHALL be drawn over that player's body, on every peer, and what is on it with it: the sticks and what hangs on them, and the pot. In front of it (nearer the bottom of the screen) the player covers it, as they cover anything. Exactly 1 player, offline, the same.

#### Scenario: Solo, lighting one where they stand
- **GIVEN** one offline player who lights a small fire where they stand
- **WHEN** it catches
- **THEN** its flames are seen before they take a step

#### Scenario: Solo, a fish on the fire they stand on
- **GIVEN** one offline player who stands on a lit fire and faces away from us
- **WHEN** a fish roasts on its sticks
- **THEN** the sticks and the fish are drawn over their head and not behind it
