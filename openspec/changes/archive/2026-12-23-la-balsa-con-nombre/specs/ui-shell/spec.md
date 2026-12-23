## MODIFIED Requirements

### Requirement: The Recuerdos page can be read at a glance
What is closed on the Recuerdos page (a keepsake, an ending, a boost out of reach) SHALL be a pale row whose letters contrast with it at least 4.5 to 1. A focused boost SHALL say its price, how many points are missing when the bank does not reach, or, with every rank bought, what giving one back returns. "−" is out while the player owns no rank, and the focus never stays on it then. With every boost bought the points line says that the points are for the raft, and once everything for the raft is bought too, that all of it is.

#### Scenario: Solo, one point short
- **GIVEN** one offline player with 1 point and Soga at 2
- **WHEN** they focus Soga
- **THEN** the page reads "Cuesta 2 puntos. Te falta uno."

#### Scenario: Everything bought
- **GIVEN** a player who owns every rank, every name and everything that flies, with 12 points banked
- **WHEN** the page opens
- **THEN** it reads "Puntos: 12. Ya lo compraste todo."

#### Scenario: Solo, every boost bought
- **GIVEN** one offline player who owns every rank and nothing for the raft, with 12 points banked
- **WHEN** the page opens
- **THEN** it reads "Puntos: 12. Gástalos en la balsa."

## ADDED Requirements

### Requirement: The raft's page
The Recuerdos page SHALL have a fourth side, "La balsa", behind a button of its own, with the names and the things to fly in one list, each under a heading with how many of how many. A row SHALL show the name and its price, or a check box once bought; one that cannot be paid SHALL be paler and still take the focus. Beside the list the page SHALL show the points, the raft with the focused row on it, what is said of it and what a press does; in English a name keeps its Spanish and has its meaning beside it. While a boost is still for sale the page SHALL be readable, sell nothing and say what opens it. From the moment it sells until the first purchase its button SHALL carry the badge of something new. It SHALL open on what the raft has on, or else on the first thing that can be bought, scrolled into view. On a phone the first tap on a row that can be bought SHALL only read it, and the second buy it. It works with keys, pad, mouse and touch, the same with exactly 1 player, offline.

#### Scenario: Solo, buying and taking off
- **GIVEN** exactly one player offline with every boost bought and points enough
- **WHEN** they press a name twice
- **THEN** the first press buys it and puts it on the raft beside the list, and the second takes it off and keeps it

#### Scenario: Too dear
- **GIVEN** the same player with 1 point
- **WHEN** the focus is on a name of 3
- **THEN** the page says that it costs 3 points and that 2 are missing

#### Scenario: Solo, on a phone
- **GIVEN** exactly one player on a phone with every boost bought and points enough
- **WHEN** they tap a name once
- **THEN** its line is read and nothing is bought; a second tap on it buys it

### Requirement: The raft's name in the lobby
The lobby's heading SHALL say whose raft it is by name when the host's has one, with how many are aboard, on every player's screen, and SHALL change as the host picks another on the Recuerdos page. The lobby of a run left for later SHALL say the name and the number it left with. What each player flies SHALL wave from a pole behind their figure on the lobby's raft. With no name the heading SHALL stay as it was.

#### Scenario: A host alone
- **GIVEN** exactly 1 player hosting whose raft has a name and a thing on its pole
- **WHEN** the lobby shows
- **THEN** the heading reads "A bordo de" and the name with "(1/4)", and the thing waves behind them

#### Scenario: A friend arrives
- **WHEN** a friend joins that lobby
- **THEN** their heading has the same name with "(2/4)"
