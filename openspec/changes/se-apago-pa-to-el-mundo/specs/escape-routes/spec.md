## MODIFIED Requirements

### Requirement: El fogón de lata
The fogón fitting SHALL give the beached raft a tin stove. A hold with one fuel and one tinder SHALL light it for the tuning's time. The pot the fitting is made with SHALL stand on it from the moment the work ends, so no second one is needed. While it burns the pot SHALL cook on it as on a fire. A player with something in hand who can light a cold stove SHALL light it with the pot on it; an empty hand, or one with nothing to light it with, SHALL be given what is in the pot and the pot back. Lighting SHALL raise smoke, but it SHALL NOT count as a lit fire. A launch SHALL take the stove and the pot on it to sea (fogon-a-bordo, crossing "The fogón goes to sea"). Every peer SHALL see it lit and the pot on it, and SHALL see it go out in the moment it does.

#### Scenario: A lone player cooks on the raft
- **GIVEN** exactly one player, offline, at a raft with the fogón, who spent their only pot on it, carrying a stick, dry grass and 2 raw fish
- **WHEN** they light it, put the fish in and cook
- **THEN** the dish is theirs, and when it burns out the pot offers its contents back

#### Scenario: Solo, what crosses
- **GIVEN** one offline player who launches with the stove lit and 2 raw fish in its pot, carrying a third
- **WHEN** they press at the stove at sea
- **THEN** they eat of the stew and the third fish stays in their bag: nothing more goes in the pot out there, as the fitting's note says

#### Scenario: Out for everybody at once
- **GIVEN** a stove with a tenth of a second left to burn, and one player offline or several
- **WHEN** it burns out on the host
- **THEN** the host tells it in that same step, without waiting for its next look at the stove
