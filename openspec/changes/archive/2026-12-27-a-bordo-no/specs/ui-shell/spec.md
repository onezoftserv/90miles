## MODIFIED Requirements

### Requirement: Rest at sea says why not
The rest key on a crossing under way SHALL say that nobody sleeps at sea, not that it is not the hour. Whoever has landed and waits for the others, or is held by the patrol, reads neither: no hour would help them, and there is no land left to hold on for.

#### Scenario: Solo, the rest key on the raft
- **GIVEN** one offline player on a crossing
- **WHEN** they press the rest key
- **THEN** the notice reads "En el mar no se duerme: aguanta hasta tierra."

#### Scenario: Landed before the others
- **GIVEN** a player whose crossing has ended and who waits for the rest of the party
- **WHEN** they press the rest key
- **THEN** no line sends them to land, nor to an hour of the day
