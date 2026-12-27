## MODIFIED Requirements

### Requirement: Teammate state word
In co-op, a teammate's row SHALL end with one state word, the first that applies: "Murió" when dead, "Sin conexión" while disconnected with their body waiting, "Cayó" when downed, "Preso" while the coast guard has them, on the island or rowed away (followed by the seconds left, "Preso 54 s", while they wait to be set ashore again), "Sin señal" while silent (coop-networking "A silent teammate is said"), "Descansa" while they lie down to rest (not at the dominoes table), "En la luna" while they have done nothing at all for 90 s, else none. Nothing at all is no step, no button held, nothing taken in hand, no phrase and no pointing; asleep, on the ground or held by the guard it does not count. "Sin conexión", "Sin señal", "Descansa" and "En la luna" are grey. Every peer, a later joiner included, reads the same word for a teammate. Solo has no teammate rows.

#### Scenario: A dropped teammate on a client
- **GIVEN** a host and two clients, Dayana and Papo, in a run
- **WHEN** Papo's client disconnects
- **THEN** Papo's row reads "Sin conexión" on the host's HUD and on Dayana's, not "Cayó"

#### Scenario: A late joiner sees the same word
- **GIVEN** Papo's client disconnected and his body waits on the sandbar
- **WHEN** another client joins the run during his 90 s
- **THEN** Papo's row on the joiner's HUD reads "Sin conexión"

#### Scenario: Back from a drop
- **GIVEN** Papo's client disconnected and Dayana's HUD shows his row as "Sin conexión"
- **WHEN** Papo joins again within 90 s from the same install
- **THEN** Papo's row on Dayana's HUD and on the host's shows no state word, and if his meters had him downed it reads "Cayó"

#### Scenario: Dead comes first
- **GIVEN** Papo's client disconnected and his body waits
- **WHEN** his meters kill him before he is removed
- **THEN** his row reads "Murió" on every peer

#### Scenario: Solo has no rows
- **GIVEN** a solo run, offline
- **WHEN** the HUD is shown
- **THEN** there is no teammate row and no state word anywhere

#### Scenario: A silent teammate
- **GIVEN** Papo's connection still open
- **WHEN** nothing has come from his game for 2 seconds
- **THEN** his row reads "Sin señal" on every other player's HUD until he is heard or given up

#### Scenario: A teammate lies down
- **GIVEN** a host and a client on an island
- **WHEN** the client's player lies down to rest, then gets up
- **THEN** their row on the host reads "Descansa", then nothing

#### Scenario: A friend rowed away
- **GIVEN** a host and a client on an island, and the coast guard has just rowed the client's player away
- **WHEN** the host looks at the crew list
- **THEN** the client's row reads "Preso" and the seconds until they are set ashore again, in the alert red, and nothing once they are back

#### Scenario: Away from the keyboard
- **GIVEN** three friends on an island
- **WHEN** Papo touches nothing for 90 s, and then takes a step
- **THEN** his row reads "En la luna" on the other two screens, then nothing

## ADDED Requirements

### Requirement: The goal while the guard holds a friend
While the guard holds a friend ashore where they can be set free (led to the dinghy or sitting in it), the objective row of every player who is free and on their feet on that island SHALL read "Suelta a Papo sin guardia al lao", after water for a friend on the ground and what a hurricane asks, and before the raft. The captive's own SHALL read who can do it ("¡Que te venga a soltar Yuni!"); hauled aboard the boat, or with nobody free, "Te agarró la guardia: aguanta". Solo: a lone player is never held with somebody free, so the first is never read.

#### Scenario: One of three is caught
- **GIVEN** three friends on an island and Papo led away by a soldier
- **WHEN** each peer draws its objective row
- **THEN** Yuni's and chela's say to set Papo free and Papo's names Yuni

#### Scenario: Alone
- **GIVEN** exactly one player, offline
- **WHEN** their objective row is drawn
- **THEN** it never says to set anybody free
