## ADDED Requirements

### Requirement: Knocking from a phone
On a phone "Toc, toc" SHALL open the phone's own menu for sending, as the invitation does, and its steps SHALL say to come back to the game, which answers nobody while it is out of sight. With no Wi-Fi it SHALL say that by the phone's data one seldom gets in, and offer no router to ask. While the host is waited for, the first back after each trip out of the game SHALL say that leaving makes the message useless, and the second SHALL leave. From a join's start until it ends or is given up the phone SHALL keep its screen lit. A phone that comes back from a call to a game it got in by "Toc, toc" SHALL go out by the same port, with no new message, for as long as the body waits.

#### Scenario: Ten minutes at the door
- **GIVEN** exactly 1 player on a phone who has sent the host a "Toc, toc"
- **WHEN** 3 minutes pass with no touch
- **THEN** the screen stays lit, and once they press "Volver" it may go dark again

#### Scenario: One back too many
- **GIVEN** exactly 1 player on a phone who has sent a "Toc, toc" and comes back from the chat
- **WHEN** they make the back gesture once
- **THEN** the window stays, still waiting, and says what leaving would cost
- **AND** a second back closes it, or, after another trip to the chat, warns once more

#### Scenario: By the phone's own data
- **GIVEN** exactly 1 player on a phone with no Wi-Fi, in the window of "Toc, toc"
- **WHEN** they read it
- **THEN** it says to find a Wi-Fi first and has no button to ask a router
- **AND** once the phone is on a Wi-Fi the button is there

#### Scenario: A call after getting in
- **GIVEN** a friend on a phone who came in by "Toc, toc"
- **WHEN** they come back after a minute and the first try gets no answer
- **THEN** the join screen says to press "Conectar" again, and that goes by the same way
