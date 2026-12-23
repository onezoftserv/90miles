## MODIFIED Requirements

### Requirement: Run summary
The run summary SHALL show what endings-progression's "Run summary", "Run summary totals", "Cause of death on the run summary", "Death one-liners" and "Restart from the summary" define, one row per player of the run with their name and fate, in the shell's theme. Those requirements own the summary's content and buttons. In solo it lists the one player. The list SHALL read from the reader outwards: their own row, what the run won, what the next run is like, the other players' rows, the libreta. "Recuerdos" SHALL open the Recuerdos page over the summary on every peer, and Volver or Esc SHALL come back to it. Up and down SHALL scroll the list, so a keyboard or a gamepad reaches all of it.

#### Scenario: Solo summary
- **GIVEN** a solo player who died after 3 minutes
- **WHEN** the summary shows
- **THEN** it lists their name as dead and a run length of 3:00, and offers "Otra vez" and "Volver al inicio"

#### Scenario: Co-op summary
- **GIVEN** a host Yuni and a client Papo who both died
- **WHEN** their summaries show
- **THEN** each lists Yuni and Papo as dead; Yuni's offers "Otra vez" and "Volver al inicio", and Papo's only "Volver al inicio"

#### Scenario: Solo, points spent before going again
- **GIVEN** a solo player whose run has just banked 3 points
- **WHEN** they press "Recuerdos", buy Soga, go back and press "Otra vez"
- **THEN** the new run starts with 1 rope, with no title in between
