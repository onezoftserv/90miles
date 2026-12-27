## MODIFIED Requirements

### Requirement: Found texts
Found texts SHALL be items a player reads from their inventory through the text's READ use, which spends nothing and may be repeated. The host picks pages whose conditions hold for the reader (one by weight, the next unread one, or all in order, as the text says); only the reader's peer opens them, one at a time in its sign-note card. The next unread page SHALL be, among those the reader has not read this run, the first in the text's order that they never read in an earlier run of their profile either, and once every page was read the one read longest ago; each reader's pages are their own, and the pages shown are remembered with the lines people told that player. Reading restores +10 morale once a player and text in a run. A text heard at a fitting rather than read (the radio fragments on El Loco's radio, island-generation "El Loco's radio") SHALL be no item and open no panel: its entries live in the fitting's data and show on the note label, and a player's first hearing of the fitting in a stay restores the same +10 morale once. Its entries are handwritten, Spanish first in the Cuban voice with formal Spanish for official speech, name generic stations only ("la emisora oficial", "una emisora de Miami"), name no real person and quote nobody real. A lone player offline reads and hears them alike. In v3, important ones call `DialogueService` with mode `text`.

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

#### Scenario: Solo, the same papers in the next run
- **GIVEN** one offline player who read the first of the bottle's four papers in an earlier run
- **WHEN** they read a bottle in this one
- **THEN** the second paper opens; the third and the fourth in the next two runs, and then the first again

#### Scenario: Two readers of one text
- **GIVEN** a host who never read the diary and a client whose player read its first page in an earlier run
- **WHEN** each reads a copy
- **THEN** the host's player gets the first page and the client's the second

### Requirement: The bottle of notes
*Una botella con papeles* (`bottle_note`) SHALL be a handwritten found text of four papers read one at a time, the next unread each read, going on from run to run ("Found texts"), and the one read longest ago once all were read: a joke about the ninety miles, a cousin the current carried past Florida to Carolina, a packing list for the raft and a curse at the current (with a clean version for "Sin malas palabras"). The papers name no one and give no year, and each fits the sign-note card in both languages. One bottle lies beside the flotsam line of the first generated island the party reaches, once a run. The same with one player offline.

#### Scenario: Paper after paper
- **GIVEN** one offline player at morale 40 who never read a bottle, on the first generated island of a run, beside its flotsam line
- **WHEN** they pick up the bottle and read it twice
- **THEN** the first read opens the ninety-miles paper, the second the Carolina paper, and their morale is 50

#### Scenario: One bottle a run
- **GIVEN** a run that found the bottle beside the flotsam line on island 3
- **WHEN** the party lands on another island with a flotsam line
- **THEN** no bottle lies beside it

#### Scenario: Clean words
- **GIVEN** one offline player with "Sin malas palabras" on
- **WHEN** they read the paper that curses the current
- **THEN** the card shows its clean version, with no swearing
