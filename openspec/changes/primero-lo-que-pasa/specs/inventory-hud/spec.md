## MODIFIED Requirements

### Requirement: No prompt for who rests
The HUD SHALL show no interact prompt while the local player rests (a siesta, the night, a bed, the wait in the shade) or sits at the dominoes table: any key gets them up, and the press that does SHALL do nothing else, E among them. What its button begins with the hands or the voice (interact, use, give, attack, the item's card, the quick chat, a slot, a crouch, a run) waits until it is let go and pressed again; a second press while they still lie there gets them up too, and no more. A direction gets them up and walks, because it is held to go somewhere, and the keys of the menu, the map and the window keep their work. The host SHALL keep to it for every player, a guest too: who rests works at nothing and swings at nothing, and an interact that is down as they get up is spent until it is let go. The prompt and its button are back as soon as they are on their feet; it is drawn once the picture is clear (ui-shell "No words over closed eyes"). Each peer decides what it draws for its own player, and solo is the same.

#### Scenario: Solo, at the dominoes table
- **GIVEN** a solo player at the dominoes table with a companion, within 1 tile of the box
- **WHEN** the HUD is drawn
- **THEN** no prompt shows, and it shows again once they are on their feet

#### Scenario: Solo, the pot on the fire
- **GIVEN** one offline player asleep beside a lit fire with the pot on it
- **WHEN** they press interact, hold it for a second and let go
- **THEN** they are on their feet and the pot is still on the fire
- **AND** the next press takes it

#### Scenario: Solo, with something in the hand
- **GIVEN** one offline player asleep with food selected, hungry, and a crab in reach
- **WHEN** use, give, attack, or the key of another slot gets them up
- **THEN** nothing is eaten, set down or struck, and the same slot is selected

#### Scenario: Solo, asleep by the workbench
- **GIVEN** one offline player asleep under the hut's roof, beside its workbench
- **WHEN** interact gets them up
- **THEN** its list does not open, and opens at the next press

#### Scenario: A guest's press that was on its way
- **GIVEN** a guest asleep beside a thing that can be picked up, whose interact reaches the host while they still lie there
- **WHEN** the host gets them up with that button still down
- **THEN** the thing stays where it is on both screens until they let go and press again

### Requirement: The prompt walks to its place
When the interact prompt goes to another place over the same thing (from over the head to under the work as a hold starts, and back as it ends), its drawing SHALL walk there in about a tenth of a second instead of jumping, unless its straight way lies over a player's body: then it SHALL be there at once, as a bubble that changes side is. A prompt that appears, or that names another thing, SHALL rise 2 px into its place. A camera or a target that moves, and a prompt that gains or loses a line, are no jump. The prompt's rect SHALL be the final one from the first frame, so clicks, the pieces that keep clear of it and the press itself wait for nothing. A speech bubble that has to give way to the prompt SHALL walk to its new place too, and the change floats over a player SHALL start above a prompt that stands in their way. Drawing only. Solo the same.

#### Scenario: Solo, a hold starts
- **GIVEN** a solo player, offline, beside a palm with the prompt over it, nobody between that place and the one under it
- **WHEN** they hold interact
- **THEN** the prompt's drawing walks to its place under the work within 0.1 s, and the hold counts from the press

#### Scenario: Solo, walking past two things
- **WHEN** a solo player, offline, walks from one pick-up to the next
- **THEN** the prompt rises 2 px into its place over the second one

#### Scenario: Solo, what the climb cost
- **GIVEN** a solo player, offline, with the prompt over their head
- **WHEN** "-5 Energía" floats over them
- **THEN** it rises from above the prompt and no part of it is behind the prompt

#### Scenario: Solo, standing between the two places
- **GIVEN** a solo player, offline, below a palm, whose body lies between the prompt's place over it and the one under it
- **WHEN** they hold interact, and when they let go
- **THEN** the prompt is at its other place from one frame to the next, and no frame has its plate on the body

### Requirement: The prompt steps aside while the player works
While the local player holds a timed interaction on a target that is not a player, or holds at a staged site whose inputs are all in, the interact prompt SHALL show only its first line (at a staged build, the stage's line, since the bar beside it is that stage's), "Sin fuerzas: come o descansa." for whoever builds with no energy left (in the name's place where the build has no stages), and, when there is one, its progress bar line, and SHALL sit with its top edge 14 px under its target instead of over it, inside the prompt's usual bounds, except aboard a vessel and where it would lie on a player ("The prompt never covers a player"). What the player's own hand does where they stand (a line, a net, a spear, a trap) keeps its prompt over their head, so the water or the sand in front of them is seen. A site that goes on by itself after a tap (a fire, a mend, something added to the raft) SHALL keep its prompt where it was, with its bar, at the tap and after it. On release it returns over the target with all its lines.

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

#### Scenario: Solo, working worn out
- **GIVEN** the same player with no energy left
- **WHEN** they hold interact
- **THEN** "Sin fuerzas: come o descansa." stands between the two for as long as they work so

#### Scenario: Solo, a job that goes on by itself
- **GIVEN** one offline player at a raft's job with its materials in, the prompt over it
- **WHEN** they tap interact and the work begins
- **THEN** the prompt shows the bar and does not move
