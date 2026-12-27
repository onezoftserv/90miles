## ADDED Requirements

### Requirement: A squall over a norte
The lines of the squall's forecast that speak of a still or a blue sky (`still_air`) SHALL NOT be said while a norte blows, and those written for a norte (`in_norte`) only then; each kind has at least one line left at any time. The rest take turns as before. Solo the same.

#### Scenario: Solo, rain on top of the wind
- **GIVEN** exactly one player, offline, on a reef where the norte already blows
- **WHEN** a squall is forecast
- **THEN** what they say does not praise the calm, and with the norte's own line the wind is named

### Requirement: The rain hides a launch once the guard has left
A weather that keeps the patrol in port SHALL say so to each player who may launch (`launch_line`) only when no boat has its people on the island or rowing in or out. While one has, that player SHALL be told so instead (`guard_ashore_line`), once, and the other line when they have gone if the weather still holds. Solo the same.

#### Scenario: Solo, a squad in the rain
- **GIVEN** exactly one player, offline, with a finished raft and a squad ashore as a squall begins
- **WHEN** the squall falls, and later the squad has rowed off with the rain still falling
- **THEN** they read first that the guards are still there, and then that nobody will see them go
