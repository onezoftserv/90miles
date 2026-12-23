## MODIFIED Requirements

### Requirement: A tap on work that is held says so
When the local player lets go of interact within 0.5 s of pressing it on something that takes a hold and would have accepted it, the HUD SHALL show the notice "Mantén [E] apretá." with the key or button in use. The same notice shows for a tap of the use button on an item whose use takes time. A press that finished, one held longer, one on a site still missing materials, and one on work that goes on by itself after a press (a fire, the raft's jobs) show nothing new, and once the player has held a press for that long, one tap of theirs does not bring it again, but two taps within 4 s on the same thing do. With a fish on the stern line it says to hold and when to ease: "Mantén [E] y afloja cuando tire." When the same tap put materials in ("What a press put in is said"), this notice comes after that one instead of replacing it. Solo the same.

#### Scenario: Solo, a tap on a palm
- **GIVEN** one offline player at the foot of a palm with coconuts
- **WHEN** they tap interact for 0.2 s
- **THEN** the notice reads "Mantén [E] apretá."

#### Scenario: Solo, they already know
- **WHEN** the same player holds for a second and lets go, or holds until the coconut comes down
- **THEN** no such notice shows

#### Scenario: Solo, a fire
- **GIVEN** one offline player at a fire site with its wood and tinder in
- **WHEN** they tap interact
- **THEN** no such notice shows and the fire is built with the button up

#### Scenario: Solo, somebody to talk to
- **GIVEN** one offline player who has filled rings before
- **WHEN** they tap twice within 4 s on something that must be held
- **THEN** the notice reads "Mantén [E] apretá."

#### Scenario: Solo, a fish on
- **GIVEN** one offline player at sea with a fish on the stern line
- **WHEN** they tap interact at the line
- **THEN** the notice reads "Mantén [E] y afloja cuando tire."
