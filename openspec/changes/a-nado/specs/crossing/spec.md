## ADDED Requirements

### Requirement: What is called to a swimmer
A rock, a waterspout or debris that will pass over a rider in the water SHALL be called on that rider's row with the nearer way out of its lane that has sea left ("¡Piedra al frente! ¡Nada pa' la derecha!", "Rock ahead! Swim right!"), from when the same would be called aboard until it has passed them or they are out of its lane. A rider in the water SHALL NOT be told to paddle or to tie down for a rock, a waterspout, debris or the cutter's light; the cutter's call tells them to keep their head low. With no vessel left, a squall SHALL be told without the order to tie down, and a swell, which sweeps nobody then, SHALL NOT be called. Each peer reads its own row from what it has; nothing is sent. With exactly 1 player, offline, the same.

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
