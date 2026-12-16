## ADDED Requirements

### Requirement: The radio brings the cutter
A crossing launched while a run flag the cutter's tuning lists in `radio_flags` is set (a passing boat's report) SHALL meet the cutter as a crossing that closes the coast does ("The cutter closes the coast"), whatever act it closes: one cutter beat in a window no other beat shares, or the in-port line when only a squall left no window. That launch SHALL spend every listed flag, on the host, whether or not a window fitted. The final crossing keeps the Strait's own cutter and gets no second one. With exactly 1 player nothing differs.

#### Scenario: Solo, reported at dawn, met at sea
- **GIVEN** exactly one offline player on the lighthouse key whose report flag `lancha_seis_aviso` is set
- **WHEN** they launch the raft for island 5
- **THEN** the crossing's plan holds one cutter beat with no other beat in its window, and the flag is no longer set

#### Scenario: Unseen, no cutter
- **GIVEN** a party on the lighthouse key with no report flag set
- **WHEN** it launches for island 5
- **THEN** the plan holds no cutter beat

#### Scenario: Every peer meets it
- **GIVEN** a host and a client launching from a lighthouse key whose report flag is set
- **WHEN** the crossing starts
- **THEN** the client's plan holds the same cutter beat as the host's, and the flag is cleared on the client too
