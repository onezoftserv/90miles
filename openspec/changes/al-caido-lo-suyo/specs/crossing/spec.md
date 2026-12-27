## ADDED Requirements

### Requirement: A danger called to whoever is down
To a rider who lies on the deck, or floats, with no strength left, or who died, the crossing HUD's row SHALL call each danger and leave out what it asks for: "¡Aleta por la derecha!", "¡Palos al frente!", "¡Ahí viene!", "¡Al agua!". They read of no turtle to let go, and no side is marked for them to go to. What asks nothing of its reader is said whole. The riders on their feet read every call as before. With exactly 1 player, offline, whoever lies on the deck in the seconds their bonuses give reads the same.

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
