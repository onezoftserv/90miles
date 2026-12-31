## MODIFIED Requirements

### Requirement: Seeds and dailies
Players SHALL be able to give a run its number, as four words, as a friend's whole message or as any phrase ("What can be typed as a clave"). A run started from a given number does not unlock keepsakes nor count for anything ("What a run gives back"). The daily run uses the UTC date.

#### Scenario: Seeded run
- **GIVEN** exactly one player offline, in a run started from a clave
- **WHEN** a keepsake's unlock condition is met
- **THEN** the keepsake is not unlocked

## ADDED Requirements

### Requirement: Four words for a run's number
Every number a run can have (1 to 4,294,967,295) SHALL have a name of four words from a fixed list of 256, one word for each of its four bytes, the highest first, and every four words of the list SHALL name one number; the name of 0, which is no run, SHALL open 1. The list and its order SHALL be the same in both languages and SHALL never change, so a name given once is good for ever. What a number deals is another matter (build-verification "The series"). The same with exactly 1 player, offline.

#### Scenario: Known names
- **GIVEN** the shipped list
- **WHEN** the numbers 1, 305419896 and 1922252571 are named
- **THEN** they are "abanico abanico abanico abrazo", "azotea carnaval croqueta guitarra" and "guagua mango chancleta bolero"

#### Scenario: Solo, there and back
- **GIVEN** one offline player whose run is called "guagua mango chancleta bolero"
- **WHEN** they type those words for another run
- **THEN** it has the same number

### Requirement: What can be typed as a clave
The game SHALL read a text without minding capitals, accents, signs or how many spaces, in this order. Four words of the list in a row, anywhere in the text, SHALL be that number's name. Any other text that still has a letter from a to z or a digit once its accents are off (ñ is n) SHALL be a phrase, and the same phrase SHALL give the same number on every copy of the game, for good. A text with neither opens nothing.

#### Scenario: Solo, a phrase
- **GIVEN** two offline players on two computers, who have never met
- **WHEN** one writes "PAN CON TIMBA" and the other "pan  con timba"
- **THEN** both get the same islands

#### Scenario: The words, or a whole message
- **GIVEN** exactly one offline player
- **WHEN** they write each of these
- **THEN** it is read as beside it

| Written | What it is |
| --- | --- |
| `Guagua  MANGO chancleta, boléro` | the name of 1922252571 |
| `90 MILLAS · Te paso la clave de mi viaje: guagua mango chancleta bolero · serie 3 · A ver hasta dónde llegas.` | the same, of series 3 |

#### Scenario: Phrases and nothing
- **GIVEN** exactly one offline player
- **WHEN** they write each of these
- **THEN** it is read as beside it

| Written | What it is |
| --- | --- |
| `PAN CON TIMBA` or `pan con timba` | a phrase: 333184448 |
| `¡El último que apague la luz!` | a phrase: 2266186332 |
| `El niño` or `EL NINO` | a phrase: 4038249410 |
| `···` | nothing |

### Requirement: A word heard wrong
Exactly four words of which three are in the list SHALL be a slip: the game names the one it does not know, offers the only word of the list that is one letter away when there is one, and opens nothing.

#### Scenario: Solo, one word heard wrong
- **GIVEN** one offline player who heard "chancleto" over the phone
- **WHEN** they write the four words
- **THEN** no trip starts, and the window says which word it does not know and which it may be

#### Scenario: Slips
- **GIVEN** exactly one offline player
- **WHEN** they write each of these
- **THEN** it is read as beside it

| Written | What it is |
| --- | --- |
| `guagua mango chancleto bolero` | a slip: "chancleto", perhaps "chancleta" |
| `guagua mango pasaporte bolero` | a slip: "pasaporte", with no guess |

### Requirement: A trip with a clave
A run started from a clave SHALL have that number and be of the kind that counts for nothing and brings nothing ("A run knows its kind"); the oficio and the look are the player's choice. "Otra vez" after it SHALL start the same number again, still a clave, which is the one exception to the new number that "A fresh run starts clean" asks for; a run started from the title is a new one. With exactly 1 player it starts offline with no lobby.

#### Scenario: Solo, the friend's islands
- **GIVEN** one player's normal run and another's, offline, with the first one's words
- **WHEN** both take the same headings
- **THEN** they walk the same islands, with the same people, weather and seas

#### Scenario: Solo, once more
- **GIVEN** one offline player whose clave has ended
- **WHEN** they pick "Otra vez"
- **THEN** the same trip starts, and it does not count either
