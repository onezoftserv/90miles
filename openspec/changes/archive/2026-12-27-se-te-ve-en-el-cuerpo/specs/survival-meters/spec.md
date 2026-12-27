## MODIFIED Requirements

### Requirement: Hits and drains are told apart
Every peer SHALL sort each body's losses of health from the health it already holds, with nothing sent for it. A loss at least the tuning's blow margin (1.5) more than the body's recent steady loss would give in the same time is a hit (a shark's 25, a crab's 5, a raid crab's 3, an ant's 2). A hit SHALL never count as part of the steady loss, so blows that come one a second are each a hit. While the body sleeps or plays, when a second of the player's holds many of the night's, the margin is the larger one the tuning names. Any other loss is a drain (thirst at 0, drowning, manzanillo). The first health a peer sees for a body, a rise and a dead body never count. Solo sorts them the same way, offline.

#### Scenario: A crab's pinch is a hit, solo
- **GIVEN** a solo run, offline, with exactly 1 player at 100 health
- **WHEN** a land crab pinches the player for 5
- **THEN** that loss counts as a hit of 5

#### Scenario: Thirst at 0 is a drain
- **GIVEN** a solo player whose thirst is 0, losing 2 health per second
- **WHEN** 3 seconds pass
- **THEN** every loss counts as a drain and none as a hit

#### Scenario: A gap in the sync is not a hit
- **GIVEN** a client whose own player is drowning in the crossing at 10 health per second
- **WHEN** half a second of the host's updates is lost and the next one shows 5 health less
- **THEN** that loss counts as a drain

#### Scenario: A hit during a drain
- **GIVEN** a player drowning at 10 health per second
- **WHEN** a shark bites them for 25
- **THEN** that loss counts as a hit of 25

#### Scenario: A late joiner sees no old hit
- **GIVEN** a co-op host at 60 health after a shark's bite
- **WHEN** a client joins and first sees the host's body
- **THEN** that client counts no hit or drain on it

#### Scenario: Healing and revives are not losses
- **GIVEN** a downed player at 0 health
- **WHEN** a teammate revives them to 30
- **THEN** nothing counts as a hit or a drain

#### Scenario: Nothing is sent for it
- **GIVEN** the player's state synchronizer
- **WHEN** this change is in
- **THEN** it lists the same property paths as before, and no message is added for hits

#### Scenario: Every bite there is, solo
- **GIVEN** a solo run, offline, with exactly 1 player whose wounds close by themselves
- **WHEN** each creature that harms at once bites them three times, a second apart
- **THEN** each of the three counts as a hit, whatever the creature

#### Scenario: A squeeze a second, seen from afar
- **GIVEN** a client that sees a teammate in a boa's coils through the host's updates
- **WHEN** the boa takes 10 health a second for four seconds
- **THEN** the client counts four hits

#### Scenario: No steady drain is a blow
- **GIVEN** a solo player who starves, thirsts, bleeds, is poisoned, burns, drowns or freezes, one at a time and all of them that go together
- **WHEN** a minute passes, awake, and a night at the speed of sleep
- **THEN** no loss counts as a hit

### Requirement: Hurt cue on the body
On a hit, every peer SHALL draw the hurt body white for 0.05 s, at any frame rate, then whole until 0.2 s after the hit so the blow is seen, then blink it until 0.6 s. A body that falls or lies SHALL never be hidden by the blink, and nor SHALL one in the middle of a swing: it is drawn white where it would have been hidden. The white and the red edge of the screen SHALL come for every hit, the small ones too, and so SHALL the flinch of a body on its feet. A drain shows nothing on the body. The cue is drawing only: it writes no position, meter, synced value or input, and a run with every art node stripped plays the same. With "Reducir destellos" on, the blink is a steady red tint for the same 0.6 s, which stands in for the white, and the edge does not flash. Solo shows it the same way with exactly 1 player, offline.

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

#### Scenario: Solo, four pinches
- **GIVEN** a solo run, offline, with exactly 1 player who stands talking
- **WHEN** a raid crab pinches them for 3 four times, a second apart
- **THEN** each pinch turns the body white, bends it and reddens the edge of the screen

#### Scenario: Struck in the middle of a swing
- **GIVEN** a solo player who swings a machete just after a dog bit them
- **WHEN** the swing is drawn
- **THEN** the body is drawn in every frame in which the blade is
