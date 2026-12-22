## ADDED Requirements

### Requirement: Everyone who came is in the ending
Every companion who travelled with the party SHALL have at least one page of their own, about them, in the ending the run gets, whatever became of them. Arrived: in each landing they can arrive in (*Todos*, *Los que llegamos*, *El Niño*, *Los que se quedan*). Died or left behind: in *Los que llegamos*, and in *Solo*, whose `alone` slot after the call home holds what reminds the lone survivor of them (Tania and Yunior keep their `last_wall` page instead). Alive with the party when the cutter wins (`companion_<id>_alive`): on the deck in *Devuelto*. Yunior arrived has *El Niño*, whose scene is his. A companion never met SHALL not be named, and a slot nobody fills adds no page. With exactly 1 player, offline, the pages are the same.

#### Scenario: One of two companions makes it
- **GIVEN** one offline player who lands with Dayana after leaving Papo behind
- **WHEN** *Los que llegamos* plays
- **THEN** Dayana's calls have a page, and Papo has his empty chair

#### Scenario: Alone, remembering him
- **GIVEN** one offline player who lands after Papo died
- **WHEN** *Solo* plays
- **THEN** after "—Mami, llegué." a car that won't start brings Papo to mind

#### Scenario: On the cutter's deck
- **GIVEN** a party whose three companions are alive when the cutter wins
- **WHEN** *Devuelto* plays
- **THEN** each of the three has a page on the deck

#### Scenario: A companion added later
- **WHEN** a new companion ships with no page for one of these fates
- **THEN** the content test fails and names the companion and the ending
