## MODIFIED Requirements

### Requirement: The porch light
From dusk to dawn the host SHALL treat a living player who is inside the post's light (within the file's reach of the lamp) and visible (not hidden, not submerged) as seen by the informer's rules: the keeper calls out on every peer, one grace clock runs for the party with its warnings, and at its end the patrol is brought sooner by the same call the informer uses and the keeper signals with a noise the patrol's noise rule hears, every `signal_every_s` seconds until dawn. The run flag `comite_informed` SHALL be set. While the grace runs, if nobody has stood in the light for `forget_s` seconds the keeper SHALL let it go and say so. The edge of the light SHALL be drawn as one ring while it is calm and as two, one inside the other, while its keeper is alarmed. A talk with the keeper at night counts as being seen. A player who never enters the light, or enters it hidden, is never seen. At dawn the lamp goes out, the alarm and the signals end, and the post trades again. In co-op the grace is the party's; a lone player has the same ways round.

#### Scenario: Solo skirts the light
- **GIVEN** one offline player at night who stays more than 4 tiles from the lamp
- **WHEN** 200 s pass
- **THEN** the keeper has called nothing and no patrol was brought

#### Scenario: Hidden in the light
- **GIVEN** one offline player at night, hidden, 2 tiles from the lamp
- **WHEN** a second passes
- **THEN** nobody was seen

#### Scenario: Seen, and out in time
- **GIVEN** one offline player who steps into the light in plain sight and is called at
- **WHEN** they leave the light and 8 s pass
- **THEN** the keeper lets it go, the light is calm, with one ring, on every peer and nothing was told to the patrol

#### Scenario: Lingering
- **GIVEN** one offline player who stays in the light
- **WHEN** 20 s pass
- **THEN** two warnings were called, the patrol's boats that were away are at the start of their approach, the flag is set, and a noise of 12 tiles is made at the lamp

#### Scenario: Dawn
- **GIVEN** the post has informed
- **WHEN** dawn comes
- **THEN** no further signal is made and the post trades again
