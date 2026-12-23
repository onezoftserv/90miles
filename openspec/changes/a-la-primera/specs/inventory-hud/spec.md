## MODIFIED Requirements

### Requirement: The prompt steps aside while the player works
While the local player holds a timed interaction on a target that is not a player, or builds at a site whose inputs are all in, the interact prompt SHALL show only its first line (at a staged build, the stage's line, since the bar beside it is that stage's) and, when there is one, its progress bar line, and SHALL sit with its top edge 14 px under its target instead of over it, inside the prompt's usual bounds. What the player's own hand does where they stand (a line, a net, a spear, a trap) keeps its prompt over their head, so the water or the sand in front of them is seen. On release it returns over the target with all its lines.

#### Scenario: One player climbs a palm
- **GIVEN** one player offline at a palm, the prompt over the palm
- **WHEN** they hold interact
- **THEN** the prompt is one line and lies under the palm's position
- **AND** when they let go it is over the palm again

#### Scenario: Over a player
- **GIVEN** a downed teammate being revived
- **WHEN** the reviver holds interact
- **THEN** the prompt stays above the teammate's head

#### Scenario: Solo, at the raft's second stage
- **GIVEN** one offline player with all of the second stage's materials in
- **WHEN** they hold interact
- **THEN** the prompt reads the stage ("Etapa 2/4: …") and that stage's percentage

## ADDED Requirements

### Requirement: What the hands are making at the bench
While this peer's own player makes something at a workbench, a small window at their feet SHALL show the recipe's name, a bar and its percentage, with the crafting list closed or open. When the work ends with the player out of the bench's reach, the notice row SHALL say "Te fuiste del banco: eso se empieza de nuevo.". A finished work says nothing of that. Exactly 1 player, offline, the same.

#### Scenario: Solo, walking off
- **GIVEN** one offline player halfway through a rope at the bench, the window at 50 %
- **WHEN** they walk three tiles off
- **THEN** the window goes and the notice says the work was left

### Requirement: A ring for what the hand does
The hold ring SHALL fill for every hold whose time is above 0 for this player, whoever sets that time: the thing, the tool in hand, or what the hand does by itself. Exactly 1 player, offline, the same.

#### Scenario: Solo, at a line
- **GIVEN** one offline player fishing from the shore with a line
- **WHEN** half its wait has passed
- **THEN** the ring by the prompt's key is half full

### Requirement: A tap that sets nothing down says so
When the give button is let go in under 0.5 s with something selected, the notice row SHALL say to hold it, and nothing is put down. With "one press" on, a press does it as before. Exactly 1 player, offline, the same.

#### Scenario: Solo
- **GIVEN** one offline player with a coconut selected
- **WHEN** they tap G
- **THEN** the coconut stays and the notice says to hold G

### Requirement: No use points at the card
Pressing use on an item that has no use SHALL say so and name the card button ("Eso no se usa así: mira su ficha, [V]."); on a phone, where the card opens by touch, only that it has no use. Exactly 1 player, offline, the same.

#### Scenario: Solo, using driftwood
- **GIVEN** one offline player with driftwood selected
- **WHEN** they press F
- **THEN** the notice points at V

### Requirement: A whole raft's work point
While the beached raft is at its maximum its work point SHALL read "Ponerle algo a la balsa" instead of "Arreglar la balsa", and its list SHALL open on the first row the raft can still take. Exactly 1 player, offline, the same.

#### Scenario: Solo, with a chest already on it
- **GIVEN** one offline player at a whole raft that has the first fitting of the list
- **WHEN** they open its list
- **THEN** the row highlighted is one the raft does not have

### Requirement: A fire underfoot is seen
A fire a player stands on SHALL be drawn over that player's body, on every peer. In front of it (nearer the bottom of the screen) the player covers it, as they cover anything. Exactly 1 player, offline, the same.

#### Scenario: Solo, lighting one where they stand
- **GIVEN** one offline player who lights a small fire where they stand
- **WHEN** it catches
- **THEN** its flames are seen before they take a step
