## MODIFIED Requirements

### Requirement: Another face at the fork
After the line that names the islands a fork offers, a peer's notice row SHALL show a page that names each of them that this install's player has stood on in an earlier run and that still has a variant they have never seen, in this run either ("En el cayo del faro hay veces que encuentras otra cosa, y no la has visto."); no page when there is none. On landing it SHALL name each island once a run (one taken up again on another day may say it once more): a later fork that offers the same one says nothing more of it. It SHALL show again, for that island alone, after the line of the reader's own turn of the arrow, and not after another player's. Whoever has left the island or was taken off it SHALL read no more of it. It SHALL say nothing of what this run rolled, and never name the secret cay. Each peer reads its own profile and nothing is sent. The same with exactly 1 player, offline.

#### Scenario: Solo, the dark lighthouse
- **GIVEN** exactly one player offline who has been at the lighthouse and never at the dark one
- **WHEN** they land before a fork that offers the lighthouse and the rocky cay
- **THEN** after the two names the row reads "En el cayo del faro hay veces que encuentras otra cosa, y no la has visto."

#### Scenario: Solo, turning the arrow
- **GIVEN** the same player, with the arrow on the rocky cay, of which they have seen both faces
- **WHEN** they turn it to the lighthouse, and then back
- **THEN** the page about the lighthouse follows "Rumbo: El cayo del faro.", and nothing follows the other turn

#### Scenario: A first run
- **GIVEN** a player who has stood on neither cay
- **WHEN** they land before the fork
- **THEN** the row says only the two names and where the arrow is

#### Scenario: Solo, the same cay at the next fork
- **GIVEN** exactly one player offline who read at one fork that the lighthouse has another face, and went elsewhere
- **WHEN** they land before the next fork, which offers the lighthouse again
- **THEN** the row says the names and nothing about its faces
