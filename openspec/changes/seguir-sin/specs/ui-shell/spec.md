## MODIFIED Requirements

### Requirement: Teammate state word
In co-op, a teammate's row SHALL end with one state word, the first that applies: "Murió" when dead, "Sin conexión" while disconnected with their body waiting, "Cayó" when downed, "Preso" while the coast guard has them, on the island or rowed away (followed by the seconds left, "Preso 54 s", while they wait to be set ashore again), "Sin señal" while silent (coop-networking "A silent teammate is said"), "Descansa" while they lie down to rest (not at the dominoes table), "En la luna" while they have done nothing at all for 90 s, "En la mar" while they are on a crossing the reader is not on, "Ya cruzó" once they are across while the reader has not left the island, else none. Nothing at all is no step, nothing done with the hands or the bag, no phrase, no pointing, and no key, button, touch or move of the mouse in any window, the libreta and the menus too; asleep, on the ground, held by the guard, on a crossing, hidden while a squad or a raid is about, or under a roof or in a dry pit while the hurricane blows, it does not count. "Sin conexión", "Sin señal", "Descansa", "En la luna", "En la mar" and "Ya cruzó" are grey. Every peer, a later joiner included, reads the same word for a teammate, but for the last two, which say where the teammate is from where the reader is: friends on one crossing read neither of each other. Solo has no teammate rows.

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

### Requirement: HUD layout
During a run the HUD SHALL keep to a 640×360 budget. The meters sit in one window inside (4,4) to (136,90), 132 wide, Salud first, each row the meter's own 7×7 picture, its label, a 50×7 bar at a fixed x and the value; Salud, Sed, Hambre and Energía always show, Ánimo and Calor only while they are not at rest ("Rows that rest hide"), Calor last, drawn as a thermometer (survival-meters "HUD bars"), and status rows follow only while they apply; the window is as tall as the rows on show. A label turns a steady orange at the warning step (50 or less, heat 50 or more) and a steady alert red at the critical one (25 or less, heat 75 or more), where the bar's outline and value also pulse; the label never pulses. Under the meters window, 2 px below its bottom edge and as wide as it, sits the raft chip while there is a raft ("Raft chip"). One window sits top-centre, centred on the screen, at (206,4) to (434,30): the clock's line and under it the journey's ("Journey row"); while the journey's line is hidden the window closes up to (206,4) to (434,20). The objective row sits under it inside (206,32) to (434,42) (a line that names friends may be wider, on the same row and with the same middle), and the weather window to its right from (438,6), 10 px tall and as wide as its words. In co-op, teammates are listed top-right inside x 526 to 636, each with their name, a health bar over a thirst bar and a state word, and a teammate's name and health strip show over their head while health is not full. The bottom band is the inventory's and the centre holds no panel. An open sign note sits top-centre under the clock row, clear of the meters, the teammate list and the centre; the journey row and the objective row yield to it, and to any paper card whose rect reaches into their band. The libreta's paper card sits under the objective row at (200,44), 240 wide, clear of the meters and the teammate list, so both rows stay in view while it is read (under the note label while that shows); while the viewer rides a crossing, whose strip owns that band, it keeps the sign note's place and the rows yield to it. The interact prompt keeps clear of the card. The secret cay's needle sits at (438,20) to (462,44), and the note label at (140,46) to (500,66).

#### Scenario: Solo HUD
- **GIVEN** a solo run, offline, with exactly 1 player
- **WHEN** the HUD is shown
- **THEN** it shows the meters, the clock row, the journey row, the objective row and the inventory strip, and no teammate list or quick-chat wheel

#### Scenario: Critical thirst
- **GIVEN** a player whose thirst is 20
- **WHEN** the HUD draws the thirst row
- **THEN** the Sed bar's outline and its value pulse while the label "Sed" is a steady alert red, and the pulse stops once thirst is above 25

#### Scenario: Warning step
- **GIVEN** a solo player, offline, with exactly 1 player, whose thirst is 40 and heat 60
- **WHEN** the HUD draws the meters
- **THEN** the labels "Sed" and "Calor" are a steady orange, nothing pulses, and every other label is cream

#### Scenario: Teammate down
- **GIVEN** a co-op run with Papo downed
- **WHEN** a teammate looks at the HUD
- **THEN** Papo's block reads "Cayó" beside his health bar, and his name and health strip show over his head

#### Scenario: The sign note keeps clear
- **GIVEN** a co-op run with three teammates listed and a sign note open showing the longest coast cay line
- **WHEN** the HUD is drawn
- **THEN** the note's rectangle overlaps none of the meters, the clock row, the teammate list, the inventory band or the centre, and the journey row and the objective row are hidden while the note is open

#### Scenario: The meters stay in their corner
- **GIVEN** a solo run, offline, with exactly 1 player who bleeds and has sunstroke, with Ánimo at 40
- **WHEN** the HUD is drawn
- **THEN** the meters window with its six meter rows and its "Insolación" and "Sangrando" rows lies inside (4,4) to (136,90), with Salud as its first row, and left of x 140, where the note label starts

#### Scenario: The rows under the clock
- **GIVEN** a solo run, offline, with exactly 1 player on the sandbar
- **WHEN** the HUD is drawn
- **THEN** the clock's line and the journey's share one window at (206,4) to (434,30), its middle the screen's, the objective row lies inside (206,32) to (434,42) centred under it, and neither overlaps the meters, the weather window, the needle's place, the note label, the teammate list's place or the crossing's strip

#### Scenario: The longest teammate block
- **GIVEN** a host with three clients, one named with 16 characters whose client is disconnected
- **WHEN** the host's HUD is drawn
- **THEN** the teammate list lies inside x 526 to 636 and y 4 to 90, shows that whole name and "Sin conexión", and overlaps neither the clock row, the objective row, the needle's place nor the sign note's place

#### Scenario: The top band holds together
- **GIVEN** a solo run, offline, with exactly 1 player in a squall carrying the broken compass, with the objective row showing its longest line in Spanish and in English
- **WHEN** the HUD is drawn
- **THEN** the meters window, the clock row, the objective row, the weather window, the needle and the note label's place overlap none of each other, nor the teammate list's place (x 526 to 636), nor the crossing strip's places ((220,68) to (420,80) and (160,81) to (480,91))

### Requirement: Objective row
The objective row SHALL name the local player's current goal in the session's language ("Objective while building the raft", "Objective at launch and at sea"), in a line that fits, inside (206,32) to (434,42) (one that names friends may be wider, on the same row and with the same middle), beside a small flag, and be hidden when no goal applies, while a sign note is open or a paper card shows in its place, while a screen is over the run and while the run summary shows. It reads only synced state, so a client's row follows the host's. Drawing only. With exactly 1 player, offline, the run can be won by following the row alone.

#### Scenario: A solo player's first frame
- **GIVEN** a solo run, offline, with exactly 1 player, once the run's opening card has left
- **WHEN** the HUD is drawn
- **THEN** the row reads "Arma la balsa: 0/6 madera" behind a small yellow flag, in a thin dark window inside (206,32) to (434,42), centred under the clock row

#### Scenario: The opening card leaves the rows in view
- **GIVEN** a solo run, offline, with exactly 1 player, whose opening card shows
- **WHEN** the HUD is drawn
- **THEN** the card's top is at y 44, centred on the view, under the objective row, and the objective row and the journey row both show

#### Scenario: A card at sea covers the row
- **GIVEN** a solo player, offline, with exactly 1 player, riding a crossing while a libreta card shows
- **WHEN** the HUD is drawn
- **THEN** the card's top is at y 22, centred on the view, the objective row and the journey row are hidden, and both show the moment the card leaves

#### Scenario: The sign note covers the row
- **GIVEN** a solo player, offline, with the objective row shown
- **WHEN** they open the hut note, and then close it
- **THEN** the objective row is hidden while the note is open and shows again after

#### Scenario: English
- **GIVEN** a solo player, offline, in English, with an empty inventory on the sandbar
- **WHEN** the HUD is drawn
- **THEN** the objective row reads "Build the raft: 0/6 wood"

## ADDED Requirements

### Requirement: Called back to the game
Whoever waits on the next shore while going on is offered (escape-routes "Going on without waiting") SHALL read, over the keys of their hands, the key that asks for it and who would no longer be waited for ("[R] Seguir sin esperar a Papo"; on a phone the button for resting comes back for it), and while a call is on, whom it calls and the seconds left ("Llamando a Papo… Si nadie contesta, seguimos en 12 s"). The one called SHALL see a window over everything, menus included, that asks whether they are still there, says who waits and in how many seconds they will be carried over, with a bell every 6 s and the game's mark in the taskbar asking for attention. The key that answers does nothing else until it is let go: no step, no blow, nothing used, dropped, opened, said or pointed at. When they answer, the others read "¡Apareció Papo!". Once carried over, their screen SHALL say so in plain words, in the form of a man or a woman, and, while they are on their feet, that they landed with everything they had, until 8 s after the first thing they press; another call in the meantime does not take that word away. On the journey's last island the run's ending takes its place. Solo has neither window.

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

#### Scenario: The key that answers
- **GIVEN** a friend who is called and who presses the key of a blow
- **WHEN** the call ends
- **THEN** no blow is struck until that key is let go and pressed again
