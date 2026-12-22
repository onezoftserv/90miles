# coop-networking

## MODIFIED Requirements

### Requirement: Quick chat
Players SHALL have a radial quick-chat, opened by holding the quick-chat button, with 8 phrases (¡Dale!, ¡Agua!, ¡Pa'llá no!, ¡Tiburón!, ¡Patrulla!, ¡Ayuda!, ¡Comida aquí!, ¡Vámonos!). With a gamepad the right stick alone points at a phrase, never the mouse beside it, and with the stick at its centre nothing is picked; with "Un toque en vez de mantener la tecla" the phrase it pointed at stays picked for 1.5 s after the stick springs back. The phrases are content data. A picked phrase goes through the host, which shows it to every player as a speech bubble over the speaker. Each phrase also plays its short voice clip once that clip exists; recorded voice lines arrive with Milestone G. In solo the wheel is hidden: the button does nothing and no bubble shows (decided 2026-11-05).

#### Scenario: Shark warning
- GIVEN a player with the radial quick-chat open
- WHEN they pick ¡Tiburón!
- THEN every player sees a ¡Tiburón! speech bubble over that player, and its short voice clip plays if one exists for that phrase

#### Scenario: Rewording a phrase
- **WHEN** a writer changes a phrase in the quick-chat content file
- **THEN** the wheel and the bubbles show the new wording with no script change

#### Scenario: No quick chat in solo
- **GIVEN** a solo player
- **WHEN** they hold the quick-chat button
- **THEN** no wheel opens and no bubble shows

#### Scenario: The mouse beside the gamepad
- **GIVEN** a player on a gamepad whose mouse rests over ¡Agua!
- **WHEN** they hold the quick-chat button and let it go without touching the stick
- **THEN** nothing is said

#### Scenario: One hand
- **GIVEN** a player on a gamepad with one press instead of a hold
- **WHEN** they press the quick-chat button, point at ¡Ayuda!, let the stick go and press again within a second
- **THEN** every player sees ¡Ayuda! over them

## ADDED Requirements

### Requirement: A silent host is given up
A client that has heard nothing from the host for 30 seconds SHALL close the connection itself, and what follows is what follows when the host leaves: the lost-connection screen, with the way back in. The time does not depend on how the line behaved before. Solo has no host to wait for.

#### Scenario: The host's computer goes off
- **GIVEN** Papo's client in a run Yuni hosts, over a line that loses and delays messages
- **WHEN** Yuni's computer goes off
- **THEN** Papo sees the lost-connection screen 30 s after the last thing he heard

#### Scenario: A long gap
- **WHEN** nothing arrives for 20 seconds and then it does
- **THEN** the run goes on as after any gap

#### Scenario: Solo
- **GIVEN** one offline player
- **WHEN** they play for longer than that
- **THEN** no connection is ever given up
