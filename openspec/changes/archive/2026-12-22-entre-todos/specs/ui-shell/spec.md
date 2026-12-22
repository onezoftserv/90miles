## ADDED Requirements

### Requirement: The raft is everyone's
In co-op, the counts of "Objective while building the raft" SHALL also include what teammates carry who are standing, connected, free and on the same island. When they cover everything still missing and the local player carries none of it, the row reads "Otros traen lo que falta" ("The others have the rest"). With exactly 1 player the counts are the player's own.

#### Scenario: A teammate has a tube
- **GIVEN** an empty raft site, Papo carrying 1 inner tube and Yuni nothing
- **WHEN** the HUD is drawn on either screen
- **THEN** both rows read "Arma la balsa: 1/2 cámaras"

#### Scenario: Nothing left to fetch
- **GIVEN** Papo carries all the current stage still needs and Yuni none of it
- **THEN** Yuni's row reads "Otros traen lo que falta" and Papo's "Lleva to' pa' la balsa"

#### Scenario: Papo goes down
- **WHEN** Papo is downed
- **THEN** what he carries no longer counts

#### Scenario: Alone
- **GIVEN** exactly 1 player, offline, carrying 1 inner tube
- **THEN** the row reads "Arma la balsa: 1/2 cámaras"
