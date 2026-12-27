## MODIFIED Requirements

### Requirement: Teammate state word
In co-op, a teammate's row SHALL end with one state word, the first that applies: "Murió" when dead, "Sin conexión" while disconnected with their body waiting, "Cayó" when downed, "Preso" while the coast guard has them, on the island or rowed away (followed by the seconds left, "Preso 54 s", while they wait to be set ashore again), "Sin señal" while silent (coop-networking "A silent teammate is said"), "Descansa" while they lie down to rest (not at the dominoes table), "En la luna" while they have done nothing at all for 90 s, "En la mar" while they are on a crossing the reader is not on, "Ya cruzó" once they are across while the reader has not left the island, else none. Nothing at all is no step, nothing done with the hands or the bag, no phrase, no pointing, and no key, button, touch or move of the mouse in any window, the libreta and the menus too; asleep, on the ground, held by the guard, on a crossing, or hidden while a squad or a raid is about, it does not count. "Sin conexión", "Sin señal", "Descansa", "En la luna", "En la mar" and "Ya cruzó" are grey. Every peer, a later joiner included, reads the same word for a teammate, but for the last two, which say where the teammate is from where the reader is: friends on one crossing read neither of each other. Solo has no teammate rows.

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

#### Scenario: Standing still on purpose
- **GIVEN** a friend on watch at the bow for 120 s, and another hidden in the brush for 120 s while a squad searches
- **WHEN** the others look at the crew list
- **THEN** neither reads "En la luna"

#### Scenario: Reading the libreta
- **GIVEN** a friend who turns a page of the libreta every 30 s for five minutes
- **WHEN** the others look at the crew list
- **THEN** their row has no state word

#### Scenario: The party parts
- **GIVEN** Yuni and Papo on an island
- **WHEN** Yuni leaves without him, and then her crossing ends while he is still there
- **THEN** her row on his HUD reads "En la mar" from the moment she leaves, then "Ya cruzó", and his row on hers reads neither

#### Scenario: Aboard together
- **GIVEN** three friends, two of whom left on one raft
- **WHEN** each looks at the crew list
- **THEN** the one ashore reads "En la mar" beside both, and the two aboard read it beside nobody

## ADDED Requirements

### Requirement: Called back to the game
Whoever waits on the next shore while going on is offered (escape-routes "Going on without waiting") SHALL read, over the keys of their hands, the key that asks for it and who would no longer be waited for ("[R] Seguir sin esperar a Papo"; on a phone the button for resting comes back for it), and while a call is on, whom it calls and the seconds left ("Llamando a Papo… Si nadie contesta, seguimos en 12 s"). The one called SHALL see a window over everything, menus included, that asks whether they are still there, says who waits and in how many seconds they will be carried over, with a bell every 6 s and the game's mark in the taskbar asking for attention. The key that answers does nothing else. When they answer, the others read "¡Apareció Papo!". Once carried over, their screen SHALL say so in plain words, in the form of a man or a woman, and that they are unhurt with everything they had, until 8 s after the first thing they press. Solo has neither window.

#### Scenario: The seconds
- **GIVEN** a call that began 18 s ago
- **WHEN** both screens are looked at
- **THEN** each says 12 s

#### Scenario: Back from the door
- **GIVEN** a friend who was carried over ten minutes ago and has touched nothing since
- **WHEN** they press a key
- **THEN** they still read what happened, for 8 s

#### Scenario: Alone
- **GIVEN** exactly one player, offline
- **WHEN** the HUD is built
- **THEN** it holds no such window
