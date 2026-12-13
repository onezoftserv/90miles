# Spec Delta: npcs-dialogue (los-encargos)

## ADDED Requirements

### Requirement: A joined companion's favours
A companion travelling with the party SHALL take its NPC's favours through the hold on its talk point, as a standing NPC does: while an open favour's step conditions hold for the player, the prompt reads `<quest>_prompt`; the completed hold makes the host apply its effects and rewards to that player, mark it done for the party, set `<quest id>_done`, tell every peer and play `<quest>_done`. Food, drink, a cure or a dose in hand come first. Solo: one player pays alone.

#### Scenario: Solo, a favour at the talk point
- **GIVEN** one offline player with Yunior in the party, carrying the solar charger and holding nothing he eats or drinks
- **WHEN** they look at his talk point and complete the hold
- **THEN** the prompt read "Darle el cargador a Yunior", the charger is gone from their inventory, the favour is done, the flag `yunior_el_telefono_done` is set and he says his `yunior_el_telefono_done` lines

#### Scenario: Food in hand comes first
- **GIVEN** the same player carrying the charger and holding cooked fish, with Yunior hungry
- **WHEN** they complete the hold
- **THEN** he eats the fish, the charger is still theirs and the favour is still open

#### Scenario: Done once
- **GIVEN** the favour done in a 1-player offline run
- **WHEN** the player carries a second charger (a restarted island laid it again) and talks to him
- **THEN** the prompt is his plain talk, nothing is taken and he chats

#### Scenario: A client pays through the host
- **GIVEN** a host and a client whose player carries the charger, with Yunior in the party (with 1 player the favour is that player's)
- **WHEN** the client's player completes the hold
- **THEN** the host took the charger from its own copy of that inventory, both peers know the favour is done, the client heard the done lines and neither peer's prompt offers the favour again

### Requirement: Yunior's charger
Yunior's first favour, *El teléfono* (`yunior_el_telefono`), SHALL ask for the solar charger (`cargador_solar`) carried anywhere in the talking player's inventory, take it, and pay nothing else. His done lines say the battery now moves and only the signal is missing; afterwards his chat says the phone charges. Solo: one player finds the charger and hands it over alone.

#### Scenario: Solo hands over the charger
- **GIVEN** one offline player with Yunior in the party and the charger in a slot they are not holding
- **WHEN** they complete the hold on his talk point
- **THEN** the charger is taken, nothing is given, and his next chat lines come from his after-charger chat

#### Scenario: Without it he chats
- **GIVEN** one offline player with Yunior in the party and no charger
- **WHEN** they complete the hold holding nothing
- **THEN** the prompt read "Hablar con Yunior", nothing is taken and he chats, his phone "charging" in the sun

### Requirement: Telling Yunior about his uncle
Yunior's second favour, *Tío* (`yunior_tio`), SHALL be the truth: it holds while the talking player holds his uncle's watch (`reloj_del_tio`) in hand, its prompt reads "Darle el reloj del tío a Yunior", and the completed hold takes the watch, costs that player 15 morale and sets `yunior_tio_done`. Afterwards his chat speaks of the watch. Told once, it is never offered again. Solo: the one player tells him and bears the cost.

#### Scenario: Solo tells him
- **GIVEN** one offline player with Yunior in the party, morale 60, holding the watch in hand
- **WHEN** they complete the hold on his talk point
- **THEN** the prompt read "Darle el reloj del tío a Yunior", the watch is gone, their morale is 45, `yunior_tio_done` is set and he says his `yunior_tio_done` lines

#### Scenario: Only the teller pays
- **GIVEN** a host and a client, Yunior in the party, the client's player holding the watch (with 1 player the teller is that player)
- **WHEN** the client's player tells him
- **THEN** the client's player loses 15 morale and the host's player loses none

### Requirement: Lying to Yunior about his uncle
Yunior's third favour (`yunior_tio_callado`) SHALL be the lie: it holds while the talking player carries the watch but does not hold it in hand, and he has not been told; its prompt reads "Decirle a Yunior que no lo has visto", and the completed hold takes nothing and sets `yunior_tio_callado_done`. Afterwards his chat waits for his uncle. The truth can still be told later; once told, the lie is never offered. Solo: the one player chooses alone.

#### Scenario: Solo lies and keeps the watch
- **GIVEN** one offline player with Yunior in the party, the watch in their inventory and driftwood in hand
- **WHEN** they complete the hold on his talk point
- **THEN** the prompt read "Decirle a Yunior que no lo has visto", the watch is still theirs, `yunior_tio_callado_done` is set, their morale is unchanged and his next chat lines come from his after-lie chat

#### Scenario: The truth after the lie
- **GIVEN** that lie told
- **WHEN** the player holds the watch in hand at his talk point and completes the hold
- **THEN** he is told: the watch is taken, the player loses 15 morale and `yunior_tio_done` is set

#### Scenario: No lie after the truth
- **GIVEN** a 1-player offline run where Yunior was told, and a second watch (a restarted island laid it again) in the player's inventory, not in hand
- **WHEN** they look at his talk point
- **THEN** the prompt is his plain talk and the hold sets no flag

### Requirement: A companion's call on the last island
A companion whose data names a last-island call SHALL call out that line to every peer once a run, on the journey's last island, while its flag (if it names one) is set: as it lands or joins there, or as the favour setting the flag is done there. Never on another island, never twice, never once it is dead or left behind. Yunior's call (`phone_call`, his missed call home) waits for `yunior_el_telefono_done`. Solo: the one player hears it.

#### Scenario: Solo lands on the last island
- **GIVEN** a 1-player offline run, Yunior in the party with the charger handed over
- **WHEN** they land on the journey's last island
- **THEN** he calls out his `phone_call` line once, and landing there again after a restart does not repeat it

#### Scenario: The charger handed over on the last island
- **GIVEN** a 1-player offline run on the last island with Yunior and the charger carried
- **WHEN** the player hands it over
- **THEN** he says his done lines and calls out `phone_call` once

#### Scenario: Not before
- **GIVEN** a 1-player offline run with the charger handed over on island 3
- **WHEN** the party lands on islands 4 and 5 of a 6-island journey
- **THEN** he does not call

#### Scenario: A client hears the call
- **GIVEN** a host and a client landing on the last island with Yunior and his charger handed over (with 1 player the host hears it)
- **WHEN** he calls
- **THEN** both peers show his `phone_call` line over him

### Requirement: Yunior's errands in the endings
Yunior's ending roles SHALL read his errands from the run's flags. *El Niño* (arrived): with the charger, his phone finds signal and a message from his mother; told, his uncle's watch is on his wrist; lied to and never told, he looks out to sea for a blue cap. *Devuelto*, alive with the charger: his mother's call reaches the cutter's deck. *Los que llegamos*, lost: the empty chair's phone has the charger plugged in, in place of the plain line. Solo: the same with one player.

#### Scenario: El Niño, both errands
- **GIVEN** a 1-player run ending in El Niño with `yunior_el_telefono_done` and `yunior_tio_done` set
- **WHEN** the ending's pages are built
- **THEN** the beach holds his phone line and then his watch line, and not his blue-cap line

#### Scenario: El Niño, the lie
- **GIVEN** El Niño with only `yunior_tio_callado_done` set
- **WHEN** the pages are built
- **THEN** the beach holds his blue-cap line and neither his phone nor his watch line

#### Scenario: Devuelto with the phone
- **GIVEN** a run ending Devuelto with `companion_yunior_alive` and `yunior_el_telefono_done` set
- **WHEN** the pages are built
- **THEN** the deck holds his call line; without the charger, or with Yunior dead, it does not

#### Scenario: The empty chair, charged
- **GIVEN** Los que llegamos with Yunior lost and `yunior_el_telefono_done` set
- **WHEN** the pages are built
- **THEN** the empty chair holds the charged-phone line and not the plain one; without the flag it holds the plain one
