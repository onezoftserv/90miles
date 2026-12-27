## ADDED Requirements

### Requirement: A launch that leaves a friend ashore
When a launch would leave on the island a friend who could still come (living, free, connected and not among its riders; one on the ground counts), the launch prompt SHALL name them before the companions who would stay ("Papo se queda", "Papo y chela se quedan"). The first press SHALL be only a warning: the host starts nothing, spends nothing and hails no carrier, whoever pressed reads who stays ("¿Y Papo? Se queda en tierra. Si es de verdad, dale otra vez.", or how many), and each friend who would stay reads who is about to go, for 6 s ("Yuni se va ya. ¡Corre o pega un grito, que te deja!"). A second press of the same player within 6 s SHALL start it. The patrol's own warning comes first. The last tide, which takes everybody, asks nothing. Solo: there is no friend to leave, and the first press goes.

#### Scenario: One of three is still ashore
- **GIVEN** Yuni and chela beside a built raft and Papo 20 tiles away, with no patrol to see them
- **WHEN** Yuni holds the launch
- **THEN** the raft stays, Yuni reads that Papo stays, Papo reads that Yuni is about to go, and chela reads nothing

#### Scenario: They mean it
- **WHEN** Yuni holds the launch again within 6 s
- **THEN** the raft leaves with Yuni and chela

#### Scenario: Solo goes at once
- **GIVEN** exactly one player, offline, beside a built raft that nobody watches
- **WHEN** they hold the launch
- **THEN** the raft leaves at the first press
