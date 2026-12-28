## MODIFIED Requirements

### Requirement: Words from out of view
A quick-chat phrase said by a teammate on the same island, or on the same crossing, SHALL show for up to 4 s on a plate with an arrow toward them when they are out of view, at the view's edge (or the free place nearest it), and when their bubble has no place to be read whole, at the free place nearest them, over no player and no name where there is such a place. The plate of a teammate in view SHALL stay where it is while nothing covers it, also after the bubble has ended; at the view's edge it follows their direction. It shows with a list, a trade or a sign open, clear of them, and not under a whole screen. While their bubble can be read it is enough. A player who watches a teammate is where that teammate is, and one who walks as a crab is where the crab is. A phrase belongs to the place it was said in: an island, one crossing, or La captura's scene. When reader and speaker go on to another together, the phrase goes in that same frame; when only one of the two does, with half of its time to come, the other's phrase goes to the notice row. In La captura's scene no bubble shows over any player, not over the dead either, so whatever any of them says, the reader too, SHALL be read for its 4 s on a plate with no arrow, over the window of whoever speaks in the scene, one above another; also when the scene stands before the open sea. Solo has no teammate and shows none.

#### Scenario: Help from far away
- **GIVEN** Papo is out of Yuni's view to the east
- **WHEN** he says "¡Ayuda!"
- **THEN** Yuni reads "Papo: ¡Ayuda!" at the east edge

#### Scenario: Help from behind the meters
- **GIVEN** Papo stands where Yuni's meters' window covers him
- **WHEN** he says "¡Ayuda!"
- **THEN** Yuni reads "Papo: ¡Ayuda!" for 4 s beside the window, with an arrow toward him

#### Scenario: A shark, and no room on the raft
- **GIVEN** a host and a client on one raft, with no room over, under or beside the client for a bubble
- **WHEN** the client says "¡Cuidao!"
- **THEN** the host reads it on a plate near them, and a third player who stayed ashore reads it in the notice row instead

#### Scenario: Watching the raft
- **GIVEN** a dead client left ashore who watches a teammate on a raft
- **WHEN** another rider says "¡Cuidao!" out of view
- **THEN** the client reads it at the view's edge, as the teammate they watch does

#### Scenario: Left on the sand
- **GIVEN** Papo ashore and out of view, who has just said "¡Espérate!"
- **WHEN** Yuni pushes off without him
- **THEN** she reads "Papo: ¡Espérate!" in the notice row

#### Scenario: Caught together
- **GIVEN** two captives in La captura's scene, ashore or after a cutter's ram
- **WHEN** one of them says "¡Ayuda!" from the wheel
- **THEN** both read it on a plate over the scene's window, clear of it and of the black bars, and it goes when the scene ends

#### Scenario: Said on the beach, not at sea
- **GIVEN** a friend's "¡Espérate!" on a plate beside the reader's meters
- **WHEN** the raft is launched with both aboard before its 4 s are up
- **THEN** the plate goes with the beach, and nothing of it is read at sea or in the notice row

#### Scenario: Solo, the quick-chat button
- **GIVEN** exactly 1 player, offline
- **WHEN** they hold the quick-chat button
- **THEN** no wheel opens, nothing is said and there is no plate

#### Scenario: The dead speak in the scene
- **GIVEN** a friend who died beside the landing, and the captain's scene that plays there with the last of the others
- **WHEN** the friend says "¡Ayuda!" from the wheel
- **THEN** every peer reads it once, on the plate over the scene's window, and no bubble is over the beach
