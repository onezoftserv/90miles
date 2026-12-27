## ADDED Requirements

### Requirement: The logros in a store
A copy of the game made for a store with achievements SHALL give that store each logro the player has won, by the logro's id: when the store is ready after the game starts, and each time the game keeps a logro just won. It SHALL compare what the profile holds with what the store holds, and give what is missing, however long ago it was won and in whatever copy. The store SHALL be a copy and nothing else: what it holds is never read into the profile, nothing is taken away from it, and no screen, run or save waits for its answer. With the store closed, absent, refusing or not knowing a name, the game SHALL be the same and say nothing, and the next start SHALL try again. No progress is sent and no pop-up of progress is asked for. A copy with no store, a test, a bot and a recording SHALL reach none. The same with exactly 1 player, and in a party each copy gives its own player's.

#### Scenario: Solo, from v1 to Steam
- **GIVEN** one offline player with twelve logros won in the copy without a store
- **WHEN** they open the Steam copy on that computer for the first time with Steam ready
- **THEN** Steam has the twelve

#### Scenario: Solo, Steam closed
- **GIVEN** one player who wins "Tocar tierra" with Steam closed
- **WHEN** they open the game the next day with Steam open
- **THEN** it is given at the title, and nothing was said in between

#### Scenario: Solo, no connection
- **GIVEN** one player with Steam open and no connection
- **WHEN** a run gives a logro
- **THEN** it is handed to Steam, which sends it when it can, and the summary was shown at once

#### Scenario: Solo, Steam has more
- **GIVEN** one player on a new computer, with an empty profile and an account that holds nine
- **WHEN** the game starts
- **THEN** Recuerdos shows none won and Steam still has nine

#### Scenario: Three friends
- **GIVEN** a host and two guests in Steam copies whose run lands
- **WHEN** the summary shows
- **THEN** each copy gives its own player's logros to its own account

### Requirement: Another account of the store
The profile SHALL remember, as a short sum that says no name, the accounts whose logros these are. The first account that comes SHALL be remembered without asking. A profile with no run ended and no logro is nobody's: the account that is in SHALL take the place of the one remembered. When another one is ready at the title, and no other question stands there, the game SHALL ask once, with "Cancelar" and two answers, the focus on the second:

| | Español | English |
| --- | --- | --- |
| Question | ¿Son tuyos también? | Are they yours too? |
| Under it | En esta computadora hay logros de otra cuenta de Steam. Si son tuyos, van también para la cuenta abierta ahora. | This computer has achievements from another Steam account. If they're yours, the account that's open now gets them too. |
| First answer | Son míos | They're mine |
| Second answer | No son míos | Not mine |

"Son míos" SHALL give that account everything won, at once and from then on. "No son míos" SHALL give it only what a run that ends while that account is the one in wins, and not what the title finds from before. "Cancelar" and Esc SHALL ask again at the next start; until there is an answer the account SHALL get what one refused would. The question SHALL open over the title by itself, take no press for its first 0.8 seconds, and never show during a run, in a lobby or on a first launch before the window of the name has closed. One that something else closed with no answer (an invitation taken on the title) SHALL come back at the next title. What was won does not change with the answer. The same with exactly 1 player.

#### Scenario: Solo, a brother
- **GIVEN** a computer whose profile has eleven logros of one account, and a brother who signs in to Steam with his own
- **WHEN** he opens the game, answers "No son míos", plays one run and wins "El invento camina"
- **THEN** his account has that one and none of the eleven, and he is not asked again

#### Scenario: Solo, the same person twice
- **GIVEN** a player who opened a second account
- **WHEN** they answer "Son míos"
- **THEN** that account gets everything, and neither account is asked again

#### Scenario: Solo, no answer
- **GIVEN** the question on the title
- **WHEN** the player presses Esc, and plays a run that wins one logro
- **THEN** that account gets that one and nothing from before, and the next start asks again

#### Scenario: Solo, a finger on its way
- **GIVEN** one player who presses the title's first button at the moment the question opens
- **WHEN** the press comes in its first half second
- **THEN** the question is still there with no answer

### Requirement: The store's list is written from the files
The names, the words in every language the store shows and the pictures that a store asks for SHALL be written by a tool from the logros' own files, so that no name is copied by hand. The tool SHALL fail, and name the file, when a text is missing, when an id has anything but small letters, digits and `_`, or when a picture has no cell. The ones with a hint SHALL be marked to stay hidden in the store until they are won.

#### Scenario: One logro more
- **WHEN** a logro's file is added and the tool runs
- **THEN** its row, its words in English and in both kinds of Spanish and its picture are in what it writes, and nothing else changed
