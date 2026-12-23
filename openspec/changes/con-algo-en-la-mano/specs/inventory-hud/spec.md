## ADDED Requirements

### Requirement: The raft's work says where she sails from
While this player's goal row says to set off, and the raft's work does not come before her launch for them, the prompt of a built raft's work point, and of a job laid on her, SHALL add the line "Pa' zarpar, párate más al <rumbo>." ("To set off, stand farther <heading>."), where the heading is the way from the player's cell to the raft's own, one of the eight the game names. The launch answers only round that cell. The line is not there while the goal is to mend her or she refuses another trip, while the player has something in the bag for the job on her, while the goal is to wait for the dark or for the hurricane, nor at the launch itself. A player the guard leads away is shown no prompt. Solo the same.

#### Scenario: Solo, ready to go
- **GIVEN** one offline player at night beside a beached raft at 100 of 100, with the goal to set off
- **WHEN** they stand on any cell she is drawn on where her work has the button, and walk the way the line says, cell by cell
- **THEN** the prompt becomes "[E] Zarpar en la balsa", without that line

#### Scenario: Solo, she needs mending
- **GIVEN** the same player with the raft at 40 of 100, and then at 10
- **WHEN** the prompt of her work is drawn
- **THEN** the line is not there

#### Scenario: Solo, a loose raft on the last bar
- **GIVEN** the same player on the last sandbar with the raft at 40 of 100 and nothing to mend her with, so the goal is to set off
- **WHEN** the prompt of her work is drawn
- **THEN** the line is there, and with a rope in the bag, when the goal is to mend her, it is not

#### Scenario: Solo, a job with nothing for it
- **GIVEN** the same player with the raft at 100, "Toldo" laid on her and nothing for it in the bag
- **WHEN** the prompt of the job is drawn
- **THEN** the line is there, and once they carry one of its materials it is not

#### Scenario: Led away
- **GIVEN** a player a soldier leads past the raft
- **WHEN** their HUD is drawn
- **THEN** it shows no prompt

## MODIFIED Requirements

### Requirement: Crafting list contents
The list SHALL have two columns, the names at the left and the highlighted recipe's own at the right, past a thin rule. The names SHALL show every known workbench recipe and every known build-site recipe whose output is a structure, sorted by each recipe's list order from its recipe file (lower first), within one order what the player can make as the list opens first, and then by Spanish name; nothing changes place while it is open. The structures a new player needs first carry the lowest orders (the fire, the rain catcher, then the two ropes the raft needs), so the list opens with "Fogata" highlighted however many item recipes the bench offers; a recipe that sets no order sorts after them. The highlighted row lies on a blue bar. Its recipe's column opens with the picture and name of what it makes and lists each input and tag as carried/needed by name, each required tool as "Con qué <tool phrase>" and an optional speed-up tool as "Más rápido con: <tool>", the first item by Spanish name that has the capability. Each of these stands beside its picture in a slot of the strip's, lit for what is carried and dark for what is short, and a line with no picture stands under the others' words. The picture and name on top are left out where the lines need their room. Anything carried fewer times than needed is dimmed; the speed-up tool never is. An item recipe whose name is not that of what it makes ends with "Sale: <count> <item>". While recipes lie above or below the rows on show, the first or last row carries how many at its right end ("↑ 2", "↓ 5"). A workbench recipe missing anything is dimmed; a build-site row is dimmed with none of its materials in the bag, or while its site lies unfinished ("Choosing a recipe"). The panel's last line names the keys that move the highlight and make the recipe, for the device in use ("[↑/↓] Mover  [E] Hacer"). Every recipe the lists offer SHALL have a picture, and its column SHALL fit whole in Spanish and English at both sizes of letters. Solo the same.

#### Scenario: The sandbar's list
- **GIVEN** a solo player at the hut's workbench carrying 3 driftwood and no tinder
- **WHEN** the list opens
- **THEN** it reads "Fogata", "Recogedor de lluvia", "Torcer soga", "Trenzar trapos" and after them the item recipes by Spanish name, and with "Fogata" highlighted it shows "3/3 Madera de la costa", a dimmed "0/1 Yesca" and "Más rápido con: Fosforera", and the "Fogata" row itself is not dimmed

#### Scenario: Partly carried
- **GIVEN** the same player carrying 2 driftwood instead
- **WHEN** "Fogata" is highlighted
- **THEN** "2/3 Madera de la costa" is dimmed

#### Scenario: A new item recipe never displaces the fire
- **GIVEN** a solo player at the hut's workbench and a known workbench recipe named "Anzuelo" that sets no list order
- **WHEN** the list opens
- **THEN** "Fogata" is the first row and highlighted, and "Anzuelo" comes after "Trenzar trapos"

#### Scenario: Long rows
- **GIVEN** a row longer than the names' column
- **WHEN** the list draws it
- **THEN** it ends in "…" and stays on one line

#### Scenario: A new recipe file
- **WHEN** a writer adds a workbench recipe `.tres`
- **THEN** the list shows it with no script change

#### Scenario: Solo, what can be made now
- **GIVEN** a solo player carrying one driftwood, one cloth and one dry grass
- **WHEN** the list opens
- **THEN** "Mechón" is the first row after the two ropes, and "Torcer soga" highlighted shows "Sale: 1 Soga"

### Requirement: Choosing a recipe
The list's highlight SHALL move with the up and down arrows, D-pad up and down, the mouse wheel and the pointer; interact (E, gamepad A) or a click chooses the highlighted row. Choosing sends the craft request for that recipe and bench to the host, which starts the craft or places the site, and closes the list. At the bench a row is dimmed exactly when choosing it now would be refused: an item recipe missing an input or a tool, a build-site recipe with none of its materials in the player's bag, and a build-site recipe whose site is still unfinished on the island. A build with some of its materials carried is not dimmed: its site takes them bit by bit. A dimmed row at the bench is refused on this peer with a Spanish reason: nothing is sent and the list stays open. Solo the same.

#### Scenario: Missing materials
- **GIVEN** a solo player at a workbench missing one input of a workbench recipe
- **WHEN** they choose that recipe
- **THEN** "Te faltan materiales." shows, nothing is sent, nothing is consumed and the list stays open

#### Scenario: Solo places a fire site
- **GIVEN** a solo player at the hut's workbench with 1 driftwood in the bag, standing on the centre of a free land cell that is not the bench's
- **WHEN** they open the list, highlight "Fogata" and press E
- **THEN** the list closes, an empty fire site lies on their cell and the prompt reads "[E] Construir Fogata"

#### Scenario: Solo, nothing for a fire
- **GIVEN** a solo player at the hut's workbench with an empty bag
- **WHEN** they open the list and choose "Fogata", and then "Recogedor de lluvia"
- **THEN** both rows are dimmed, "Te faltan materiales." shows each time, no site appears and the list stays open with what each one takes in sight

#### Scenario: A client places a site
- **GIVEN** a host and a client at the workbench, the client with 1 driftwood in the bag
- **WHEN** the client chooses "Recogedor de lluvia"
- **THEN** the host places the site, and both peers show it at the same place

#### Scenario: A second fire site
- **GIVEN** a solo player who placed a fire site and has not finished it
- **WHEN** they choose "Fogata" again
- **THEN** its row was dimmed, "Eso ya está en obra." shows, no craft request is sent, no second site appears and the list stays open
