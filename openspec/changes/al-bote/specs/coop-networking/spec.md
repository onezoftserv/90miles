## MODIFIED Requirements

### Requirement: Rematch with the same party
A co-op host's rematch SHALL start a new run with every client still connected, on the connections they already have. The host opens a new lobby. Each connected client ends its run and sends its join request again with the same name and player id, so the host knows each player as before. Nobody reconnects and the port stays open. A client still on its summary joins the new lobby the same way, behind it, and tells the host once that its player is reading and once when they are done (endings-progression "Rematch from a co-op summary"); the host takes either only from a player in its lobby. Solo has no rematch: its "Otra vez" starts a solo run at once (endings-progression "Restart from the summary").

#### Scenario: Two players again
- **GIVEN** a host Yuni and a client Papo, both on their run summaries
- **WHEN** Yuni picks "Otra vez"
- **THEN** once Papo picks "Al bote", both lobbies list Yuni (anfitrión) and Papo, Papo's client opened no new connection, and the host knows Papo by the same player id as in the run that ended

#### Scenario: A client still in its run
- **GIVEN** a host whose run has ended and a client whose summary has not shown yet
- **WHEN** the host picks "Otra vez"
- **THEN** the client's run ends and its lobby shows, as everyone's does

#### Scenario: The host starts at once
- **GIVEN** a host who picks "Otra vez" and then "Empezar viaje" before a client's join request has arrived
- **WHEN** that join request arrives
- **THEN** the client joins the new run under way with its HUD, as any joiner does

#### Scenario: A client that never asks again
- **GIVEN** a host who picked "Otra vez"
- **WHEN** a connected client sends no join request for 10 s
- **THEN** the host disconnects it, as it does any peer that never asks to join

#### Scenario: Solo again
- **GIVEN** exactly 1 player, offline, whose run has ended
- **WHEN** they pick "Otra vez"
- **THEN** a solo run starts at once with no lobby, and nothing is sent over the network
