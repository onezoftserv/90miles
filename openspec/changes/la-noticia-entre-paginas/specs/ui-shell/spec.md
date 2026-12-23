## ADDED Requirements

### Requirement: A raft mended first needs no telling
What the landing cost the raft SHALL NOT be said once the raft has more points than it landed with: whoever mended it knows both that it was loose and how it is mended.

#### Scenario: Solo, mended before it was said
- **GIVEN** one offline player whose raft landed with 70 points of the 100 it had at sea, the notice row taken
- **WHEN** they mend it before the row is free
- **THEN** the row never says what the landing cost it

### Requirement: The hurricane is announced once
What the player says the first time ever they see the hurricane SHALL NOT repeat what they say as it comes in, in Spanish or in English.

#### Scenario: Solo, the first hurricane
- **GIVEN** one offline player who has never seen the hurricane
- **WHEN** it comes in
- **THEN** one line says it is here and where to go, and the next says something else
