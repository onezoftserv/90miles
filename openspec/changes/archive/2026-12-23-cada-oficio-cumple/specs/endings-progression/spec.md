## ADDED Requirements

### Requirement: Whose level counts
Under what a level eases and how a run moves it, the Recuerdos page SHALL say that in somebody else's run the host's level counts. It fits the page at every level, in both languages. A lone player reads the same page.

#### Scenario: Solo, reading the page
- **GIVEN** exactly one player offline at level 0, 3 or 8
- **WHEN** the Recuerdos page opens
- **THEN** the level's lines end with "En la partida de otro cuenta el nivel del anfitrión.", and the whole page is inside the view

### Requirement: A landing without you
What an install counts of its landings is runs, and its words SHALL say so: the Recuerdos record ("Llegaron: 4"), the oficio window ("Con este oficio ya llegaron 2 viajes tuyos.") and the prize of the first landing with an oficio, which for a player who died before their people landed reads "Primer viaje de Pescador que llega." and for one who landed "Primera llegada de Pescador.". What counts does not change.

#### Scenario: Dead on the way
- **GIVEN** a party of two whose first player, a Pescador, died on island 5 and whose second lands, the first landing of that install as a Pescador
- **WHEN** the first player's summary shows
- **THEN** the prize reads "Primer viaje de Pescador que llega."

#### Scenario: Solo, alive
- **GIVEN** exactly one player offline, a Pescador, on an install that never landed as one
- **WHEN** they land
- **THEN** the prize reads "Primera llegada de Pescador."

## MODIFIED Requirements

### Requirement: What a level gives
Each level SHALL give a modest, data-set share: Construcción 7% faster bench, build and mend work and every other repair hold, multiplied with the recipe's background multiplier and the oficio's work factor (a Mecánico: 2.14 times at level 1, 2.70 at level 5); Pesca 8% shorter net cast and 8% better odds for bait that player puts in la nasa; Medicina 8% more health from an item tagged medicine; Navegación divides the energy lost when thrown into the water on a crossing by 1 + 8%. Solo: the same.

#### Scenario: Solo, the next craft is shorter
- **GIVEN** one offline player who has just reached Construcción 1
- **WHEN** they start a 10 s bench recipe
- **THEN** it takes 10 / 1.07 s

#### Scenario: Medicine in practised hands
- **GIVEN** a player with Medicina 1 at 50 health
- **WHEN** they use aloe, which gives 5 health
- **THEN** their health is 55.4 and the item's file is unchanged

#### Scenario: A fall at sea
- **GIVEN** a rider with Navegación 1 and 100 energy
- **WHEN** they are thrown into the water
- **THEN** they lose 10 / 1.08 energy

### Requirement: Endings seen
Each install SHALL keep the endings whose scene its player has read, in `user://perfil.cfg`. A player who died before the party landed reads none. The Recuerdos page SHALL list every ending: a read one by its name, any other as "¿?", each with one line on how it is reached, which asks for no more than the ending does: *Todos* asks for the companions who came along, never for people met and left where they were. The run summary SHALL name the ending read, whether it is new, and how many of them are read. An ending's name and hint are read from its dialogue file. Nothing is synced between peers.

#### Scenario: A first landing alone
- **GIVEN** a new profile and exactly one player offline
- **WHEN** the player lands with nobody
- **THEN** the summary reads "Final nuevo: Solo. Llevas 1 de 6."

#### Scenario: An ending not read
- **GIVEN** a profile that has read only *Solo*
- **WHEN** the player turns the Recuerdos page to "Finales"
- **THEN** the other five read "¿?", and each says how it is reached when focused

#### Scenario: Dead before the landing
- **GIVEN** a party of 2 in which the client died and the host lands
- **WHEN** the summaries show
- **THEN** the host's profile keeps the ending and the client's does not

#### Scenario: Solo, somebody met and not asked along
- **GIVEN** exactly one player offline who met Papo, brought Dayana and lands with her alive
- **WHEN** the ending is picked
- **THEN** it is *Todos*, as its line says: "Llega con to' los que se montaron contigo, sin perder a nadie."

### Requirement: What the run won
The run summary SHALL show, under the reader's own row and the heading "Lo que ganaste", one prize for each thing the run won for this install: its picture (a star when it has none), its name and what it is good for or where it is picked. In order: an ending read for the first time, an oficio, keepsakes, hairs and hats, the plants and the recipes kept for good, the journey's islands reached for the first time (never on an install's first run), and the people met for the first time. The prizes SHALL come out one after another with a sound, or all at once with "Reducir destellos". A run that won nothing SHALL show no heading. Under it, "Para el próximo viaje" SHALL hold the points, the skills whose carried level this run raised, the level and the closest thing to win. After the Recuerdos page closes, the points SHALL be the ones left. The album's total SHALL say how many kinds were seen first in this run. In co-op each player reads their own. The secret cay is never named. The same with exactly 1 player, offline.

#### Scenario: Solo, a keepsake won
- **GIVEN** exactly one player offline whose run opens *Pluma de galleguito*
- **WHEN** the summary shows
- **THEN** under "Lo que ganaste" it shows the feather, "Recuerdo nuevo: Pluma de galleguito." and "Las gaviotas no te quitan na' de lo que llevas arriba."

#### Scenario: Solo, a plant for good
- **GIVEN** exactly one player offline whose run named the noni for the first time
- **WHEN** the run ends, landed or not
- **THEN** the summary has the prize "Ya conoces: noni.", and the next run's summary does not

#### Scenario: Four lost at sea
- **GIVEN** a party of four who all died, whose third player opened a keepsake
- **WHEN** that player's summary shows
- **THEN** it lists their own row, "Lo que ganaste", "Para el próximo viaje" and then the other three rows

#### Scenario: Nothing new
- **GIVEN** a profile that carries Construcción 2 and a run that opens nothing and raises no skill
- **WHEN** the summary shows
- **THEN** it has no "Lo que ganaste" and no line about skills

#### Scenario: Solo, points spent on the page
- **GIVEN** a solo player whose summary reads "+3 (tienes 5)"
- **WHEN** they buy Soga for 2 points on the Recuerdos page and come back
- **THEN** the summary reads "Puntos de experiencia: te quedan 3."

#### Scenario: Solo, a new way off
- **GIVEN** exactly one player offline who had only left by raft and now rode the turtle
- **WHEN** the summary shows
- **THEN** "Lo que ganaste" reads "Otra manera de salir: la Vieja." and "Van 2 de 15."
