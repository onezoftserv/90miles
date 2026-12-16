## MODIFIED Requirements

### Requirement: Found texts
Found texts SHALL be items a player reads from their inventory through the text's READ use, which spends nothing and may be repeated. The host picks pages whose conditions hold for the reader (one by weight, the next unread one, or all in order, as the text says); only the reader's peer opens them, one at a time in its sign-note card. Reading restores +10 morale once a player and text in a run. A text heard at a fitting rather than read (the radio fragments on El Loco's radio, island-generation "El Loco's radio") SHALL be no item and open no panel: its entries live in the fitting's data and show on the note label, and a player's first hearing of the fitting in a stay restores the same +10 morale once. Its entries are handwritten, Spanish first in the Cuban voice with formal Spanish for official speech, name generic stations only ("la emisora oficial", "una emisora de Miami"), name no real person and quote nobody real. A lone player offline reads and hears them alike. In v2, important ones call `DialogueService` with mode `text`.

#### Scenario: Reading twice
- GIVEN a player with morale 50 and an unread found text
- WHEN they read it twice
- THEN their morale is 60

#### Scenario: Hearing the radio twice
- **GIVEN** one offline player with morale 50 at El Loco's powered radio
- **WHEN** they hear two broadcasts an hour apart
- **THEN** their morale is 60

#### Scenario: The broadcasts read right
- **GIVEN** the radio cave's broadcasts
- **WHEN** they are checked
- **THEN** each has Spanish and English words and a station, every station is "La emisora oficial" or "Una emisora de Miami", and no broadcast names a real station

#### Scenario: Pages in order
- **GIVEN** one offline player carrying a text of five pages read all in order
- **WHEN** they read it and put each page away
- **THEN** the five pages open one after another in the sign-note card and the card closes after the fifth

#### Scenario: Only the reader sees it
- **GIVEN** a host and a client whose player carries a found text
- **WHEN** the client's player reads it
- **THEN** the client is told its pages, the host is not, and the client's player gains the morale on the host

## ADDED Requirements

### Requirement: The Special Period diary
*El diario del Período Especial* SHALL be a handwritten found text of four pages: a teacher's diary of what her family ate in 1993 (a sixteen-hour blackout, milordo, grapefruit steak, the Chinese bicycle). A read shows the next page, and the first again after the last. One lies beside the hardwood hammock, the mangrove key's old camp, on every mangrove key the party reaches. The same with one player offline.

#### Scenario: A day at a time
- **GIVEN** one offline player at morale 40 on a mangrove key
- **WHEN** they pick up the diary beside the hammock and read it twice
- **THEN** the first read opens the blackout page, the second the milordo page, and their morale is 50

### Requirement: The envelope of three generations
*El sobre de tres generaciones* SHALL be a handwritten found text of five pages read all in order: letters from 1965 (Camarioca), 1980 (Mariel) and 1994 (the base), a 2017 note (wet foot, dry foot ended) and an unsent visa-lottery form, with first names only. It lies beside the keeper's house or the mangrove's hardwood hammock, each with a 40% chance on the island that reaches it, on at most one island a run. The same with one player offline.

#### Scenario: Once a run
- **GIVEN** a run whose roll comes up beside the hammock of the mangrove key on island 3
- **WHEN** the party reaches a lighthouse key on island 4 whose roll also comes up
- **THEN** the envelope lies only beside the hammock
