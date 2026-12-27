## ADDED Requirements

### Requirement: Who needs help goes before a danger already told
Of what is met on a crossing, only who needs help (data: the castaway, the turtle in a net) SHALL come before a danger that was told for its line's time and lands later than a rock's lead. The call of a shoal, of another raft or of any other SHALL wait until no danger has the row, and be said if it is still out there. Solo, offline, the same.

#### Scenario: Solo, a shoal as a squall comes
- **GIVEN** one offline rider told to tie down, with a shoal coming into sight
- **WHEN** the line's own time has passed and the squall has not
- **THEN** the row still says to tie down

#### Scenario: Solo, a castaway as a squall comes
- **GIVEN** one offline rider told to tie down, with a castaway coming into sight while the squall is more than 5 s away
- **WHEN** the line's own time has passed
- **THEN** the row says that he is out there

### Requirement: Nobody hides from a cutter that sees nothing
While fog blinds the cutter, its warning and the call of its side SHALL say that it cannot see, and SHALL NOT say to tie down, to lie flat or to put a light out. Both cutters, the guard's and the American one, SHALL have such lines in both languages, each within two rows. With the air clear the lines are the usual ones, and when it clears while the cutter is there its side SHALL be called again. Solo, offline, the same.

#### Scenario: Solo, the cutter in the fog
- **GIVEN** one offline rider on a raft in fog with a cutter due from the east
- **WHEN** it is called
- **THEN** the row says that it is on the right and cannot see them

#### Scenario: Solo, the fog lifts over it
- **GIVEN** the same rider, told so
- **WHEN** the fog lifts before the cutter has gone by
- **THEN** the row calls it again and says to tie down or paddle the other way

### Requirement: The opening waits for whoever is overboard
A crossing's opening SHALL NOT be shown to a rider in the water, with their vessel afloat or broken, unless the crossing is one that is swum, nor to a dead one. Its time SHALL stand still meanwhile, so that it comes back whole once they are aboard, except a page that was up for its reading time, which counts as read. Solo, offline, the same.

#### Scenario: Solo, thrown in as the Stream opens
- **GIVEN** one offline rider who falls in as the Gulf Stream's opening tells them to stay aboard
- **WHEN** they are in the water, and then back on deck
- **THEN** the row says how to get back aboard, and then the opening again for its whole time

## MODIFIED Requirements

### Requirement: What is called to a swimmer
A rock, a waterspout or debris that will pass over a rider in the water SHALL be called on that rider's row with the nearer way out of its lane that has sea left ("¡Piedra al frente! ¡Nada pa' la derecha!", "Rock ahead! Swim right!"), from when the same would be called aboard until it has passed them or they are out of its lane. A rider in the water SHALL NOT be told to paddle or to tie down for a rock, a waterspout, debris or the cutter's light; the cutter's call tells them to keep their head low (in fog, that it cannot see). With no vessel left, a squall SHALL be told without the order to tie down, and a swell, which sweeps nobody then, SHALL NOT be called. Each peer reads its own row from what it has; nothing is sent. With exactly 1 player, offline, the same.

#### Scenario: Solo, a rock over a swimmer
- **GIVEN** one offline player swimming after their raft broke, with a rock coming down their lane
- **WHEN** it shows on the sea
- **THEN** the row says a rock is ahead and which way to swim, and it leaves once they are out of its lane

#### Scenario: Solo, the call is worth following
- **GIVEN** the same player
- **WHEN** they swim the way the row says
- **THEN** the rock does not cut them

#### Scenario: Solo, the cutter's light
- **GIVEN** one offline player swimming when the cutter is called
- **WHEN** the row says it
- **THEN** it names the side of the light and neither a rope nor a paddle
