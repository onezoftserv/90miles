## MODIFIED Requirements

### Requirement: A choice that takes time
A set piece's choice with `after_s` SHALL, when taken, start a wait instead of closing the piece: its line is read by everyone, and it is due `after_s` seconds later on the run's clock, so whatever makes the clock faster shortens it. Meanwhile the piece SHALL stay open with its other choices, and one of them taken SHALL call the wait off. The prompt SHALL show the hours of the clock left, as the HUD counts them, then that it is close and that it is time.

#### Scenario: A lone player loses patience
- **GIVEN** one offline player waiting
- **WHEN** they take another of the piece's choices
- **THEN** that one closes the piece and the wait never pays

#### Scenario: A lone player looks at the wedding
- **GIVEN** one offline player who chose to stay for the wedding, 360 s of the clock away
- **WHEN** they look at its prompt then, 20 s before it, and once it is due
- **THEN** it says "(faltan 12 h)", "(ya casi)" and "(¡ya es hora!)", and in English "(in 12 h)", "(any minute now)" and "(it's time!)"
