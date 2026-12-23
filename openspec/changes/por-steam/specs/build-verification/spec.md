## ADDED Requirements

### Requirement: The names asked of the add-on
Every call and every signal of Steam's add-on that the way in uses, and the peer's class, SHALL stand in the one list of the Steam copy's names, in `tools/build`, each with the number of arguments it takes, the optional ones included. The backend SHALL use nothing that is not in it. The pretend Steam of the tests SHALL have every one of those names, with those numbers.

A script SHALL compare the list with the add-on itself, where there is one, and fail naming what is missing or takes another number of arguments: an add-on that changed a name between versions is found when the Steam copy is made, and not by two friends in two houses. It gives no app number and needs no Steam running. The other copies hold no add-on and SHALL pass their import, smoke and GUT without it, as today ("No platform SDK needed"). Solo plays the same whatever the list says.

#### Scenario: A name that changed
- **GIVEN** an add-on in which `lobby_chat_update` has one argument fewer
- **WHEN** the script runs
- **THEN** it fails and names that signal, with both numbers

#### Scenario: A name written wrong in the backend
- **GIVEN** a call in the backend that is not in the list
- **WHEN** the Python tests of the tools run, with no add-on
- **THEN** a test names the call and its line

#### Scenario: Exactly 1 player, with no add-on
- **GIVEN** the Steam copy's backend on a machine without the add-on
- **WHEN** exactly 1 player boots to the title and picks "Jugar a solas"
- **THEN** the run starts offline with no error in the log
