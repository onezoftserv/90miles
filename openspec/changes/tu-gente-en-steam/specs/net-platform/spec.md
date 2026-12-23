## ADDED Requirements

### Requirement: The parties of one's friends
A platform backend SHALL be able to say in which parties of this same game the player's friends are, with a target to join each one (`NetBackend.friends_playing()`). A backend that knows no friends, as by address, answers that it has none, and a platform that did not start does the same.

- One party SHALL be one entry, however many friends are in it. Parties are told apart by the platform's own token, never by a name.
- A party SHALL be listed only once a look ("A look before asking") has said that it is there. That look SHALL also bring who hosts, the island and the day, both 0 in the lobby.
- The entry SHALL carry the name of whoever hosts when they are on the player's list. If not, it carries one of the friends in it, the same one for as long as they are in it, and says that this friend is not the host.
- A friend who plays another game, who plays alone, or whose party the look cannot see is not listed.
- A party ends for the list when a look says that it is gone or when no friend is in it any more, even if it goes on with others. If a friend is in it again, it is open again in its place.
- When the platform cannot say, because it closed or its line is down, what was listed SHALL stay as it was.
- It SHALL be read only while the title or the join screen shows. In a lobby, in a run and on every other screen this list asks the platform nothing.

On Steam, friends are the ones on the account's own list, and a friend is in a party when Steam says that they play this same app and gives a lobby that is a whole number above 0; anything else there, a text included, is no lobby. A name that Steam does not have yet is asked for, and the entry gets it when it comes.

#### Scenario: Three friends, two parties
- **GIVEN** Yuni hosting with Papo aboard, and Robertico in the party of somebody who is not on the list
- **WHEN** the friends are read
- **THEN** there are two entries: Yuni's, as host, and Robertico's, as a friend who does not host

#### Scenario: Who is left out
- **GIVEN** a friend alone in a run, one in another game, one whose lobby is the text "No valid lobby", and one whose lobby has no host in it
- **WHEN** the friends are read
- **THEN** there is no entry and no error

#### Scenario: Not signed in
- **GIVEN** a Steam that answers -1 when asked how many friends there are
- **WHEN** the friends are read, with nobody listed and with Yuni's party listed
- **THEN** there is no entry in the first case and hers stays in the second, and they are read again later

#### Scenario: The friend goes, the party stays
- **GIVEN** the party of somebody who is not on the list, with Papo and Robertico in it, listed by Papo's name
- **WHEN** Papo leaves it, and then Robertico
- **THEN** the entry has Robertico's name after the first, and has ended after the second

#### Scenario: A name that comes late
- **GIVEN** a friend whose name Steam gives first as "" or "[unknown]"
- **WHEN** Steam says that it knows them
- **THEN** the entry was "Alguien de tu lista", and from then on has their name

#### Scenario: Exactly 1 player, on the title and in a run
- **GIVEN** exactly 1 player with Steam open
- **WHEN** they are on the title for a minute and then play alone for a minute
- **THEN** Steam was asked who is playing during the first minute and never during the second

#### Scenario: Exactly 1 player, in the plain copy
- **WHEN** exactly 1 player opens "Unirse" in a copy without a platform
- **THEN** the backend says that it knows no friends, and nothing is asked of any network

### Requirement: What Steam's friends list says
In the Steam copy, with Steam open, the player's friends SHALL read on Steam's own list where the player is, each in the language of their Steam. It is so alone and in a party. The game hands over a token and two numbers, and Steam puts the words, from texts uploaded beforehand:

| Token | When | Español | English |
| --- | --- | --- | --- |
| `#EnLosMenus` | on any screen that is not one of the next | En los menús | In the menus |
| `#PorSalir` | in a lobby | Por salir | About to set sail |
| `#EnIsla` | in a run, with nobody else aboard | Isla %isla%, día %dia%, a solas | Island %isla%, day %dia%, solo |
| `#EnIslaConGente` | in a run, with somebody else aboard | Isla %isla%, día %dia%, con su gente | Island %isla%, day %dia%, with friends |
| `#EnElMar` | on a raft between two islands | En alta mar, día %dia% | At sea, day %dia% |

The island and the day SHALL be the ones a host tells the platform ("What the platform hears of the party"), so the list and the row in "Unirse" give the same numbers. Whoever is in the lobby or the run of a party that has a lobby on Steam, with somebody else aboard, SHALL also hand over that lobby and how many are aboard, and Steam shows them together; whoever is alone or came by address hands over neither. Somebody whose body still waits counts as aboard. It SHALL change within 2 seconds of the place, also under a stopped run, and nothing is sent while nothing changes. It never holds a player's name, the name of an island or a way to join: joining is the lobby's.

The texts SHALL be kept in the repository in three languages, English, Spanish of Spain and Spanish of Latin America, the last two letter for letter the same, and a check SHALL compare them with the tokens and the keys the game uses. With Steam closed, and in the other copies, nothing is sent.

#### Scenario: Exactly 1 player, alone
- **GIVEN** exactly 1 player with Steam open, in a run alone on their third island, on day 4
- **WHEN** a day passes, they put to sea and they land
- **THEN** Steam was given `#EnIsla` with 3 and 4, then with 3 and 5, then `#EnElMar` with day 5, then `#EnIsla` with 4 and 5; no lobby was handed over; and the run menu open for a minute sent nothing

#### Scenario: Two in one party
- **GIVEN** Yuni hosting by Steam with Papo aboard, in a run
- **WHEN** Papo leaves for the title and the 90 seconds of his body pass
- **THEN** until he left both had handed over the same lobby and the number 2; his then says `#EnLosMenus` with no lobby, and hers, once the 90 seconds are over, `#EnIsla` with no lobby

#### Scenario: A token without its words
- **GIVEN** a token in the game that is missing in one of the three texts, or a key written differently
- **WHEN** the check runs
- **THEN** it fails and names the token and the text

#### Scenario: Exactly 1 player, Steam closed
- **WHEN** exactly 1 player plays with Steam closed
- **THEN** nothing is sent, nothing is written in the log about it, and the run is as in every copy
