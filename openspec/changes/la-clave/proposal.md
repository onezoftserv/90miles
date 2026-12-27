> v2. Fourth of the daily's ten changes (`docs/v2/README.md` has the order). Needs `que-viaje-es` and `la-serie`. Written on 2026-12-22 against main `5f42786b`; check the file names again before starting.

## Why

"Asere, me tocó una isla con dos tiburones y una boda." Today that is all a friend gets: the story. The run's number, which would give them the same islands, the same people and the same sea, is never shown, and there is nowhere to type one.

A number of ten digits is no use over the phone either. Four words are: *guagua mango chancleta bolero*.

## What Changes

- **Every run has four words.** There are 256 words (`palabras.md`) and four of them name every number a run can have. They stand in the run menu and on the summary, with "Copiar la clave".
- **"Tengo una clave"** in the oficio window (alone) and in the host's lobby (with friends). It takes the four words, a friend's whole message, or any phrase at all: `PAN CON TIMBA` is a trip too. Capitals, accents and spaces do not matter.
- **The window says what it understood as you write:** a whole clave, a phrase, or four words with one it does not know, which it names (`«chancleto» no está en la lista. ¿Será «chancleta»?`) and does not open.
- **A trip with a clave does not count** (`que-viaje-es`), and the window says so before anybody starts.
- **"Otra vez" after a clave is the same trip**, since that is what the player came for. The title's "Jugar a solas" goes back to a new one.
- **In the lobby it is the party's.** The lobby is made again on the same connection, as after "Otra vez", and everybody reads the words.
- **A clave never holds the secret cay**, or its words would be all over the internet in a day. The game does not say so.
- **The message names its series**, and the game says when it is not this copy's: same words, other islands.
- **Solo:** all of it, offline. No server, no account, no link.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `endings-progression`: MODIFIED "Seeds and dailies"; ADDED "Four words for a run's number", "What can be typed as a clave", "A trip with a clave".
- `ui-shell`: ADDED "Tengo una clave", "The words to give a friend".
- `coop-networking`: ADDED "The party's clave".
- `secret-cay`: MODIFIED "Existence roll".

## Impact

- New: `game/scripts/run/clave.gd` (static), `clave_words.gd` and `resources/clave_words.tres` (the 256 words), `scripts/run/share_text.gd`, `scenes/shell/clave_screen.gd/.tscn`.
- Changed: `scenes/shell/oficio_screen.gd`, `title_screen.gd`, `lobby_screen.gd/.tscn`, `summary_screen.gd/.tscn`, `game_shell.gd`, `scenes/ui/pause_menu.gd/.tscn`, `scenes/net/coop_session.gd` (`receive_trip`, the seats of the lobby), `run_rematch.gd`, `scenes/levels/sandbar_island.gd` (the secret's piece), `tools/build/serie_card.gd` (the words on the card), `tools/text/en_menus.json`, `locale/en.po`, `docs/GAME_DESIGN.md`.
- About 1,120 lines: 420 of code, 60 of texts, 460 of tests, 180 of documents. No art.
