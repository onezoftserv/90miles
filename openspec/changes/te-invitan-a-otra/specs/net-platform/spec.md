## MODIFIED Requirements

### Requirement: Join requests from outside the game
An invitation (an invite, a platform "join game" or a launch argument) SHALL start joining at once when there is nothing to leave: on the title, the settings, the credits, Controles or Recuerdos; on a join screen with no join under way; on the summary of a run played alone, of a run the player has left, or of a party that has nobody else in it or whose host has left, once the summary takes presses; and on the host-lost screen when no body of the player's may still be waiting, or when the invitation is to the very party just lost. A run that was still loading then never starts. Where there is something to leave, which is a run, a lobby, the summary of a party the player is still in with its host there, or a body that may still be waiting after the host was lost, the game SHALL ask first (ui-shell "An invitation during a run" and "An invitation with no run under way"), and no run or lobby SHALL end without an answer. While a join is under way, a lobby is opening or the window of a host who is on the phone stands, the invitation SHALL wait until that is over. An invitation to the party the player is in or is joining, or to their own, SHALL do nothing. ENet reads the launch argument `--connect=<address[:port]>`, port 7777 by default, the only invitation there is by address. With 1 player, an invitation never ends a solo run by itself.

#### Scenario: Launch argument joins
- **GIVEN** the game started with `-- --connect=127.0.0.1:7780`
- **WHEN** the title shows
- **THEN** the join screen shows "127.0.0.1:7780" with "Conectando…" and the run is built as a client

#### Scenario: Request during a solo run
- **GIVEN** exactly 1 player in a solo run
- **WHEN** a join request from outside the game arrives
- **THEN** the game asks and opens no session; after "Me quedo" the run goes on offline, and back on the title no join starts

#### Scenario: Request on the title
- **GIVEN** the title screen
- **WHEN** a join request from outside the game arrives
- **THEN** the join screen opens already connecting, showing the request's label

#### Scenario: Request while a solo run loads
- **GIVEN** exactly 1 player who has just picked "Jugar a solas", with the run still loading
- **WHEN** a join request from outside the game arrives
- **THEN** the join screen shows, connecting, and the run that was loading does not start over it

#### Scenario: Request on the summary of a lone run
- **GIVEN** exactly 1 player on the summary of a run played alone, its buttons taking presses
- **WHEN** a join request from outside the game arrives
- **THEN** the join screen opens already connecting, with no question

#### Scenario: Request to the party one is in
- **GIVEN** a client in a run
- **WHEN** an invitation to that same party arrives
- **THEN** nothing is asked, nothing is said, and nothing is kept for later

## ADDED Requirements

### Requirement: Two invitations are remembered
The game SHALL remember two invitations at most, with the time each came: the first in line and one behind it. A third SHALL take the place of the one behind. One to a party already remembered SHALL renew it where it stands, with its time. The one behind comes up when the first is refused, or turns out to be full, gone or of another version. An invitation that came on an earlier screen or run than the one the player is in now SHALL always be asked and never start joining by itself, even where a new one would; and if the look finds its party gone it SHALL be forgotten without a word. Getting into a lobby or a run by an invitation SHALL forget the others that came before the player accepted it. Nothing of this is written to disk. It is the same with exactly 1 player.

#### Scenario: One behind the other
- **GIVEN** exactly 1 player, alone in a run, with the question about Yuni's invitation up
- **WHEN** Papo's and then Robertico's arrive, and the player picks "Me quedo"
- **THEN** the question about Robertico's comes next, and Papo's is never asked

#### Scenario: Kept from before
- **GIVEN** exactly 1 player whose run ended while an invitation waited, 12 minutes after it came
- **WHEN** they go back to the title
- **THEN** the title asks about it and says that it came 12 minutes ago; no join starts by itself

#### Scenario: Kept from before, and gone
- **GIVEN** the same, and the look answers that the party is gone
- **WHEN** the title shows
- **THEN** nothing is asked or said, and the invitation is forgotten

#### Scenario: The same friend again
- **GIVEN** an invitation of Yuni's from ten minutes ago, waiting
- **WHEN** Yuni invites the player to the same party again
- **THEN** one invitation is remembered, with the new time and the new target

### Requirement: A look before asking
A platform backend SHALL be able to look at a party without joining it (`NetBackend.look(target)`), now or some frames later: whether it is still there, how many are in it and how many fit, its version and whether this copy can meet it, and the kind, date and `run_id` of its trip when it is a trip of the day. A backend that cannot look, as by address, SHALL answer at once that it cannot tell. The game SHALL look each time before it asks about an invitation or tells of it, and once more when the player says yes, and SHALL wait 3 seconds at most, also while the run is stopped. With no answer it SHALL ask all the same and say that it could not check; after a yes it SHALL go ahead. A party that is full, gone or not to be met SHALL be said and not asked about, and the invitation forgotten; the run, the lobby or the summary goes on. A party where the player's own body is still waiting is never full for them. A join that starts with no question is not looked at first: the join itself says how it goes.

In these lines, and in every one of this change, "Yuni" is the invitation's label with the game's own limit of 16 letters, or "alguien" ("somebody") when it brings none.

| When | Español | English |
|---|---|---|
| Full | La partida de Yuni está llena: ya van cuatro. | Yuni's game is full: four are already aboard. |
| Gone | La partida de Yuni ya se cerró. | Yuni's game has already closed. |
| Another version | Yuni tiene la versión 0.1.900 y tú la 0.1.863. Hace falta la misma. | Yuni has version 0.1.900 and you have 0.1.863. They have to match. |
| The same version, another copy | Yuni tiene otra copia de la misma versión. Hace falta la misma. | Yuni has another copy of the same version. They have to match. |
| Under the question, with no answer to the look | No se pudo mirar si queda sitio. | There was no way to check for room. |

#### Scenario: A full party
- **GIVEN** exactly 1 player, alone in a run, and an invitation to a party of four
- **WHEN** the look answers
- **THEN** the notice row says that Yuni's game is full, the run does not stop, and nothing is asked

#### Scenario: It fills up while the player thinks
- **GIVEN** the question up, and the party's last place taken meanwhile
- **WHEN** the player picks "Me uno"
- **THEN** the window says that it is full, with "Volver" as its only button, and the player is still in their run

#### Scenario: No answer to the look
- **GIVEN** exactly 1 player, alone in a run, and a backend that never answers the look
- **WHEN** 3 seconds have passed since the invitation came
- **THEN** the question comes, and under it "No se pudo mirar si queda sitio."

#### Scenario: A backend that cannot look
- **GIVEN** the ENet backend and any target
- **WHEN** it is asked to look
- **THEN** it answers at once that it cannot tell, and touches no network
