## MODIFIED Requirements

### Requirement: The attack button
A press of `attack` (Space, the right trigger) SHALL ask the host to swing what the player holds. The host picks the nearest creature that can be struck within the weapon's reach, from where the player stands. When it finds none at the press it SHALL look once more, by the same rule, as the stroke is drawn across (a third of the swing's time, 0.08 s), with the same weapon still in hand and the player still able to swing: one that came into reach meanwhile is struck by that swing, and every peer is told so and draws the stroke toward it, where its drawing of that swing is still in the stroke; an arm already on its way down stays as it is, and the blow counts all the same. A swing that struck at the press does not look again, so no swing strikes twice; the energy, the noise of the swing and the wait for the next one are the press's, once. The hit SHALL do the weapon's damage (a bare hand's without a weapon) times the background's melee factor, times the sneak multiplier when the creature is asleep, tangled or after nobody. A swing SHALL cost energy and make noise, and the noise of a swing and of a landed hit SHALL carry its tuning radius times the background's noise factor (the Ex-militar's 0.5; 1 for anyone else). A landed hit SHALL spend a use of the weapon, and no swing SHALL be possible again until the weapon's period has passed. A downed, captive, resting or diving player SHALL not swing, and the press that gets a sleeper up is no swing (inventory-hud "No prompt for who rests"); one held by a boa or a crocodile still can (creatures-ai "A creature that is gone holds nobody": alone, it is a way out). Solo: works with exactly one offline player.

#### Scenario: Too soon
- **GIVEN** a player who just swung a spear
- **WHEN** they press attack 0.3 s later
- **THEN** nothing happens

#### Scenario: A sneak hit
- **GIVEN** a crab that is after nobody
- **WHEN** a player hits it with a machete
- **THEN** it takes three times the machete's damage

#### Scenario: The Ex-militar fights quietly
- **GIVEN** one offline Ex-militar who swings at nothing
- **WHEN** the swing's noise is made
- **THEN** it carries half the tuning's swing radius

#### Scenario: A creature in mid-attack
- **GIVEN** one offline player with a knife beside a barracuda darting at them
- **WHEN** they hit it
- **THEN** the blow does the knife's damage with no sneak multiplier

#### Scenario: Solo, a dog in the air
- **GIVEN** one offline player with a machete, and a feral dog a tile and a half past its reach that leaps at them at 8 tiles a second
- **WHEN** they press attack and the dog is in reach as the blade crosses
- **THEN** the dog loses the machete's damage once, on that step, and the machete one use

#### Scenario: Solo, once a swing
- **GIVEN** one offline player whose press struck a crab, and a second crab that runs into reach before the blade crosses
- **WHEN** the blade crosses
- **THEN** neither crab loses anything more

#### Scenario: Solo, nobody comes
- **GIVEN** one offline player who swings at the air
- **WHEN** the blade crosses and nothing is in reach
- **THEN** it is a miss, and a crab that comes into reach one step later is not struck by it

#### Scenario: A guest's early swing
- **GIVEN** a host and a client, and a crab that comes into the client's reach just after their swing reaches the host
- **WHEN** 0.1 s pass on the host
- **THEN** the crab is struck once by the client's swing, and both peers see its flash

#### Scenario: Solo, woken with the attack button
- **GIVEN** one offline player asleep with a machete selected, a crab in reach
- **WHEN** they press attack
- **THEN** they get up, the crab loses nothing and the machete no use
