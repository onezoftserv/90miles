## MODIFIED Requirements

### Requirement: A loss line only after a loss
A `loss` slot in an ending scene SHALL show the scene's loss lines only when someone was lost: a player dead or gone, or a companion met who neither arrived nor stayed of his own will. *Los que llegamos* sets its empty chair there; *Solo* counts heads there for the last of a party.

#### Scenario: Two who both made it
- **GIVEN** two players who land, no companion met and nobody dead
- **WHEN** the ending plays
- **THEN** it is *Los que llegamos*, with no empty chair

#### Scenario: The last of a party
- **GIVEN** a 4-player run whose last living player lands alone after 3 drowned
- **WHEN** the ending plays
- **THEN** it is *Solo*, and after the vessel's line they count heads and get one

#### Scenario: Solo, and Tomás stayed on the last cay
- **GIVEN** one offline player whose only companion, Tomás, asked to stay on the last cay and did
- **WHEN** the ending plays, in any of its tellings
- **THEN** Tomás waves goodbye, and no line speaks of somebody missing

### Requirement: Rematch from a co-op summary
The summary of a co-op host whose run ended SHALL offer "Otra vez", with the focus, beside "Volver al inicio". It takes every player still connected to the lobby of a new run, with no one joining again (coop-networking "Rematch with the same party"). A client's summary shows the note "Esperando al anfitrión…" instead, with "Recuerdos" in focus. When the host picks "Otra vez", a client's summary SHALL stay up, with whatever it has open (the ending's scene, Recuerdos): the note turns to "Ya se está armando otro viaje. Mira lo tuyo, pero no te duermas: sale cuando diga el anfitrión." ("Another run is getting ready. Look around, but don't doze off: it leaves when the host says.") and "Al bote" ("To the boat") shows, in focus unless a page is open; it takes that player to the lobby they are already in. Until then the host's lobby SHALL read "(mirando lo que ganó)" ("(looking at what they won)") beside their name. If the host starts the run first, they go into it with everyone. What they choose or buy on that summary SHALL count for the new run. A host alone gets the same "Otra vez" and a lobby with only themselves; a solo run keeps its own "Otra vez" ("Restart from the summary").

#### Scenario: The co-op buttons
- **GIVEN** a host and a client whose run has ended
- **WHEN** their summaries show
- **THEN** the host's offers "Otra vez", with the focus, beside "Volver al inicio", and the client's offers "Recuerdos", with the focus, and "Volver al inicio", with the note "Esperando al anfitrión…"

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
- **THEN** the summary stays with "El anfitrión cerró la partida." and no "Al bote"

## ADDED Requirements

### Requirement: A nickname counts what its words say
Each thing a nickname asks for SHALL be counted where it happens in the run, and only when it is what the words say: a rope pulled tight at sea counts for each player pulling it; standing somebody up counts only for somebody else; a catch taken from a trap counts as fishing only when it came out of the water.

#### Scenario: Solo, up from a last stand
- **GIVEN** one offline player in their last stand
- **WHEN** they drink and stand up
- **THEN** nothing is counted for having got people off the ground

#### Scenario: Solo, ropes
- **GIVEN** one offline player who pulls six ropes tight over the run
- **WHEN** the summary gives nicknames
- **THEN** the one for the ropes can be theirs
