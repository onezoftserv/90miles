## MODIFIED Requirements

### Requirement: Hurt cue on the body
On a hit, every peer SHALL draw the hurt body white for 0.05 s, at any frame rate, then whole until 0.2 s after the hit so the blow is seen, then blink it until 0.6 s. A body that falls or lies SHALL never be hidden by the blink. A drain shows nothing on the body. The cue is drawing only: it writes no position, meter, synced value or input, and a run with every art node stripped plays the same. With "Reducir destellos" on, the blink is a steady red tint for the same 0.6 s. Solo shows it the same way with exactly 1 player, offline.

#### Scenario: Solo pinch blinks the body
- **GIVEN** a solo run, offline, with exactly 1 player
- **WHEN** a land crab pinches the player
- **THEN** the player's sprite is white for 0.05 s, whole until 0.2 s, then blinks, and is drawn as before 0.6 s after the pinch

#### Scenario: A drain does not blink
- **GIVEN** a solo player whose thirst is 0
- **WHEN** health drains for 3 seconds
- **THEN** the sprite never blinks

#### Scenario: A teammate's hit shows on their body
- **GIVEN** a co-op run with Yuni hosting and Papo on a client
- **WHEN** a crab pinches Yuni
- **THEN** Yuni's body blinks on Papo's screen as well as on Yuni's

#### Scenario: Reduce flashes
- **GIVEN** a player with "Reducir destellos" on
- **WHEN** a shark bites them
- **THEN** their sprite is tinted red for 0.6 s and is never drawn white or hidden by a blink

#### Scenario: Same run with a hit, art or no art
- **GIVEN** the solo sandbar run with fixed intents that checks drawing never changes the simulation
- **WHEN** a crab pinches the player during it, once with art and once with every art node stripped
- **THEN** the positions, meters, inventories and creature states are equal at every frame

#### Scenario: A fall is seen whole
- **GIVEN** a solo player, offline, at 5 health
- **WHEN** a hit downs them
- **THEN** the sprite is white for 0.05 s and is never hidden while it falls and lies
