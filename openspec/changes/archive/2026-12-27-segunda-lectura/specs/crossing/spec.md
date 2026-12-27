## MODIFIED Requirements

### Requirement: A danger called to whoever is down
To a rider who lies on the deck, or floats, with no strength left, or who died, the crossing HUD's row SHALL call each danger and leave out what it asks for: "¡Aleta por la derecha!", "¡Palos al frente!", "¡Ahí viene!", "¡Al agua!". They read of no turtle to let go, and no side is marked for them to go to. What asks nothing of its reader is said whole: the call of a cutter that the fog blinds, and, to whoever is shown it ("The opening waits for whoever is overboard"), the page a crossing opens with when it says only what is so (that the plane called the American cutter in, or that the cutter sees nothing in this fog); a page that says how to hide or that the course has to be held is kept from them. The jellyfish are called to them without the order to turn, and no way of the far squall's line, nor of the page in fog, orders anything to anybody. The riders on their feet read every call as before. With exactly 1 player, offline, whoever lies on the deck in the seconds their bonuses give reads the same.

#### Scenario: Two on a raft, one down
- **GIVEN** Papo down on the deck, Yuni on her feet and a fin on the left
- **WHEN** it is called
- **THEN** his row reads "¡Aleta por la izquierda!" and hers goes on with where to go and what to hold

#### Scenario: A squall
- **THEN** Papo reads "¡Ahí viene!" and no order to tie down

#### Scenario: In the water
- **GIVEN** Papo thrown in with no strength left
- **THEN** he reads "¡Al agua!" and is not told to climb aboard

#### Scenario: Alone
- **GIVEN** exactly 1 player, offline, aboard and on their feet
- **THEN** every call reads as it did

#### Scenario: Solo, the cutter in fog
- **GIVEN** one offline player who lies on the deck in a last stand as a crossing with a cutter begins, in fog
- **WHEN** the crossing's opening page shows
- **THEN** it says that the cutter is out there and sees nothing, and orders nothing
- **WHEN** the air is clear instead
- **THEN** no page tells them how to keep out of its light

#### Scenario: Solo, jellyfish ahead
- **GIVEN** the same player, who knows how to read the water, and jellyfish ahead of the raft
- **WHEN** they are called
- **THEN** the row reads "¡Medusas al frente!" and does not say to turn
