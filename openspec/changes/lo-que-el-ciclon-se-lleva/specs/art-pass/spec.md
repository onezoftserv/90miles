## MODIFIED Requirements

### Requirement: What lies behind a big picture shows
A picture that turns see-through round whoever stands behind it SHALL do the same round a sign, a chest, a box of dominoes and a heavy find, and round what lies on its own row inside its width. The hole SHALL be cut on the pixel grid in two hard steps, with no fade: three tenths of the picture left inside, and a closed edge of one pixel in the outline's tone where the picture is, one edge for holes that meet. Round a find it SHALL be no bigger than the find's own picture and its edge. What is concealed SHALL open nothing. A lower picture that still hides the ground behind it (24 to 40 px tall) SHALL open round loose items and those same things only, never round a person, who shows over it. A sign SHALL open round people, creatures, what is built and what lies on the ground alike, whatever its height, from the first pixel behind where it is drawn, and not for whoever stands clear of its top. The beached car, the shrine and the other Ánimo places, the comité's porch, a well that stands, the wedding's arch and the signs SHALL turn see-through as the places do, each sorted with the people by its foot; the comité's light lies on the ground under them, and the promise's candle is drawn before the shrine. Each peer reads its own screen, nothing hidden from a peer opens a circle, and it changes nothing of play.

#### Scenario: The bus stop's sign, solo
- **GIVEN** one offline player and a sign one cell behind the bus stop
- **WHEN** the island is drawn
- **THEN** the bus stop is opened round the sign, by a hole as big as the sign's picture and one pixel more on each side

#### Scenario: Solo behind a low sign
- **GIVEN** one offline player, a lit fire and a loose fish behind a sign that has a palm beside it
- **WHEN** the island is drawn
- **THEN** the sign is opened round all three

#### Scenario: Somebody behind the bird colony
- **GIVEN** a person and a loose egg behind the bird colony
- **WHEN** it is drawn
- **THEN** it is opened round the egg and not round the person

#### Scenario: Solo behind the shrine
- **GIVEN** one offline player at the Virgencita's shrine who has made their promise
- **WHEN** they walk round behind it
- **THEN** the shrine is drawn over them and opened round them, and the burning candle is seen before its stones

### Requirement: A storm's gusts are seen
While a squall or a hurricane blows, its wind SHALL come in gusts: a front that crosses the island from east to west every few seconds, whose strength at a place and a moment is a pure function of the day clock and the place, so every peer sees the same gust with nothing sent. In a gust the rain thickens, a pale sheet with a leaning ragged edge goes by, wind streaks fly in bunches, the palms bend further, and leaves, sheaths and fronds are torn off land where something grows, never off the sea. The pale sheet and the thick rain SHALL be drawn only of the gusts that came into the view since the storm broke; the streaks, the palms and the sound of one already in it are as ever. Between gusts a streak or two fly alone. `StormOverlay.gust_rose` tells a gust's arrival over the viewer once. The rain keeps to its share of the view. Drawing only.

#### Scenario: One gust for everything
- **GIVEN** one offline player on an island with palms in a squall
- **WHEN** a gust crosses the view
- **THEN** the thick rain, the bunch of streaks and the palms' deepest lean go west together

#### Scenario: The storm breaks
- **GIVEN** one offline player and a warned hurricane
- **WHEN** it comes in while a gust is half way across the view
- **THEN** that gust's sheet and thick rain are not drawn, the next one's come in from the east side, and the sea is no paler than it was the frame before

#### Scenario: Nothing flies off the sea
- **GIVEN** one offline player on a raft crossing in a squall
- **WHEN** gusts cross the view
- **THEN** the rain and the streaks show them, and no leaf flies

#### Scenario: Reduced flashes
- **GIVEN** "Reducir destellos" on, in a hurricane
- **WHEN** the storm is drawn
- **THEN** no streak, no sheet and nothing torn off is drawn, the palms lean without swaying, and the rain falls as before

## ADDED Requirements

### Requirement: The hurricane is seen to take what it takes
As the hurricane comes in, each thing it takes SHALL be seen going on every screen that has it in view, for a second and a half or a little more: an untied raft rises, comes apart and goes in pieces over the ground into water near it, a way with the wind counting as some tiles nearer than one across or against it (with none within 8 tiles they are blown off with the wind and thin away), with planks and splinters flying and spray where a piece meets the sea; a rain catcher and a solar still tumble the same way, turned by quarters; a boat lost to it drifts out and thins away. Pieces SHALL move in whole pixels, at most 12 steps a second. The site that takes the raft's place SHALL be drawn once the raft has gone. Drawing only: what is taken is taken, and the site can be used, at the same moment as ever. Off the screen nothing is drawn, and a peer whose screen comes to the island later sees it as it is. The same with exactly 1 player, offline.

#### Scenario: Solo, the raft that was not tied
- **GIVEN** one offline player beside an untied raft on the storm key
- **WHEN** the hurricane comes in
- **THEN** the raft lifts, breaks and goes into the sea in pieces, and the empty site is seen after it

#### Scenario: The family's boat
- **GIVEN** a host and a client who have the family's untied boat in view
- **WHEN** the hurricane comes in
- **THEN** both see it drift out to sea and thin away within two seconds, and neither can use it from the first of them

#### Scenario: Solo in the house, the raft out of view
- **GIVEN** one offline player whose view does not reach the raft
- **WHEN** the hurricane takes it
- **THEN** nothing is drawn for it, and when they come back the empty site is there

### Requirement: A tied raft looks tied
A raft tied down against the hurricane SHALL be drawn with ropes from its corners to pegs on the land round it, under whoever walks there, for as long as it is tied, on every peer, a joiner's and a kept run's too. No peg SHALL stand in the sea. The same with exactly 1 player, offline.

#### Scenario: Solo ties the raft
- **GIVEN** one offline player who has just finished tying the raft down
- **WHEN** they look back at it
- **THEN** ropes hold it to pegs in the sand, and they are there until it sails

### Requirement: The boat's tarp goes on in a puff
When a carrier that lies in view changes its picture because the work on it is done (the family's boat tied down under its tarp), a puff of dust, the one of any finished work, SHALL open on it on every peer. One that is so already when the island is first drawn SHALL open none.

#### Scenario: Solo ties the family's boat
- **GIVEN** one offline player at the end of the hold on the family's boat
- **WHEN** the tarp and the ropes are on it
- **THEN** the puff opens on the boat in the same frame
