## ADDED Requirements

### Requirement: One rope, to the soldier who leads
Whoever is led on a rope ("Captives are led on their feet") SHALL be drawn with one rope at most, and it goes to the soldier who has them: another of the squad who comes past on the way back to the boat, however near, gets none. A guest is not told who leads. It draws the rope to the one it saw lead them, else to the nearest, and never to two; when he walks off and another is nearer, the rope is the other's. It is the same with exactly one player and with frames of any length.

#### Scenario: Solo, another one comes past
- **GIVEN** exactly one offline player just caught, and a second soldier who had run up to them too
- **WHEN** the squad goes back to its boat and the second one, who drags nobody, walks past them
- **THEN** there is one rope all the way, from their hands to the soldier who caught them

#### Scenario: A guest who saw nothing of the catch
- **GIVEN** a host and a client who first sees the squad on its way back, a soldier who leads nobody beside the captive
- **WHEN** he goes on ahead
- **THEN** the client has drawn one rope at every moment, and in the end it goes to the soldier who leads on the host's screen

### Requirement: Nobody sits in a guard's boat in the colours of a blow
Whoever gets into a guard's boat, or is hauled aboard, in the moment after a blow SHALL be drawn whole in it from the first picture ("Whoever is in a guard's boat sits in it"): the white, the blink and, with "Reducir destellos", the red of the blow stay with their own figure, which rests meanwhile, and end there. It is drawing only.

#### Scenario: Solo, bitten just before
- **GIVEN** exactly one offline player in the water whom a shark has bitten a quarter of a second ago
- **WHEN** the launch hauls them aboard
- **THEN** their figure is seen on the deck in every picture, in its own colours, with "Reducir destellos" on or off
