## MODIFIED Requirements

### Requirement: Fade at the run's end
When the run ends, the screen SHALL fade to white on a peer whose player landed at the journey's end and to black on every other peer and for every other ending (death, the cutter); with "Reducir destellos" on, the landing's fade is a soft tone from the data, never full-screen white. The summary or the landing card is shown at once, as before, and the fade clears over it. A crossing that ends after the run is over SHALL NOT fade the screen again.

#### Scenario: A solo death
- **GIVEN** one offline player who dies of thirst
- **WHEN** the run ends
- **THEN** the summary is the screen on show in that frame, the fade is black, and it is clear within 2 s

#### Scenario: A solo landing
- **GIVEN** one offline player leaving the journey's last island alive
- **WHEN** the run ends
- **THEN** the fade is white, and with "Reducir destellos" on it is the soft tone

#### Scenario: A solo death at sea
- **GIVEN** one offline player who dies aboard a crossing
- **WHEN** the crossing reaches its end behind the summary
- **THEN** the summary stays on show and nothing fades over it

#### Scenario: A party's run over with a crossing under way
- **GIVEN** a host and a client whose run is over with a crossing still under way
- **WHEN** it ends
- **THEN** neither screen fades again
