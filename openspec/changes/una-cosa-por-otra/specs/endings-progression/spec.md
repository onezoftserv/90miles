## MODIFIED Requirements

### Requirement: Rematch from a co-op summary
The summary of a co-op host whose run ended SHALL offer "Otra vez", with the focus, beside "Volver al inicio". It takes every player still connected to the lobby of a new run, with no one joining again (coop-networking "Rematch with the same party"). A client's summary shows the note "Esperando a quien hospeda…" instead, with "Recuerdos" in focus. When the host picks "Otra vez", a client's summary SHALL stay up, with whatever it has open (the ending's scene, Recuerdos): the note turns to "Ya se está armando otro viaje. Mira lo tuyo, pero no te duermas: sale cuando diga quien hospeda." ("Another run is getting ready. See how you did, but don't doze off: it leaves when the host says.") and "Al bote" ("To the boat") shows, in focus unless a page is open; it takes that player to the lobby they are already in. Until then the host's lobby SHALL read "(mirando lo que ganó)" ("(looking at what they earned)") beside their name. If the host starts the run first, they go into it with everyone. What they choose or buy on that summary SHALL count for the new run. A host alone gets the same "Otra vez" and a lobby with only themselves; a solo run keeps its own "Otra vez" ("Restart from the summary").

#### Scenario: The co-op buttons
- **GIVEN** a host and a client whose run has ended
- **WHEN** their summaries show
- **THEN** the host's offers "Otra vez", with the focus, beside "Volver al inicio", and the client's offers "Recuerdos", with the focus, and "Volver al inicio", with the note "Esperando a quien hospeda…"

#### Scenario: A host alone again
- **GIVEN** exactly 1 player hosting, with nobody joined, whose run has ended
- **WHEN** they pick "Otra vez"
- **THEN** the lobby shows with them alone and "Empezar viaje", on the port they already opened

#### Scenario: A friend still reading
- **GIVEN** a host and a client on their summaries, the client with its Recuerdos page open
- **WHEN** the host picks "Otra vez"
- **THEN** the client's page and summary stay, "Al bote" is on the summary, and the host's lobby lists them as "Papo (mirando lo que ganó)"; once they press it their lobby shows and the host's lists plain "Papo"

#### Scenario: The host does not wait
- **GIVEN** a client still on its summary after the host's "Otra vez"
- **WHEN** the host picks "Empezar viaje"
- **THEN** the client goes into the run with its HUD

#### Scenario: Picked after the call
- **GIVEN** a client still on its summary after the host's "Otra vez"
- **WHEN** they choose a keepsake there, press "Al bote", and the run starts
- **THEN** the keepsake is in their bag

#### Scenario: The host closes that lobby
- **GIVEN** a client still on its summary after the host's "Otra vez"
- **WHEN** the host closes the lobby
- **THEN** the summary stays with "Quien hospeda cerró la partida." and no "Al bote"
