## MODIFIED Requirements

### Requirement: Crafting list contents
The list SHALL show every known workbench recipe and every known build-site recipe whose output is a structure, sorted by each recipe's list order from its recipe file (lower first), within one order what the player can make as the list opens first, and then by Spanish name; nothing changes place while it is open. The structures a new player needs first carry the lowest orders (the fire, the rain catcher, then the two ropes the raft needs), so the list opens with "Fogata" highlighted however many item recipes the bench offers; a recipe that sets no order sorts after them. The highlighted row lists each input and tag as carried/needed by name, each required tool as "Con qué <tool phrase>" and an optional speed-up tool as "Más rápido con: <tool>", the first item by Spanish name that has the capability. Anything carried fewer times than needed is dimmed; the speed-up tool never is. An item recipe whose name is not that of what it makes ends with "Sale: <count> <item>". While recipes lie above or below the rows on show, the first or last row carries how many at its right end ("↑ 2", "↓ 5"). A workbench recipe missing anything is dimmed; a build-site row never is. The panel's last line names the keys that move the highlight and make the recipe, for the device in use ("[↑/↓] Mover  [E] Hacer"). Solo the same.

#### Scenario: The sandbar's list
- **GIVEN** a solo player at the hut's workbench carrying 3 driftwood and no tinder
- **WHEN** the list opens
- **THEN** it reads "Fogata", "Recogedor de lluvia", "Torcer soga", "Trenzar trapos" and after them the item recipes by Spanish name, with "↓ 5" on the last row on show, and with "Fogata" highlighted it shows "3/3 Madera de la costa", a dimmed "0/1 Yesca" and "Más rápido con: Fosforera", and the "Fogata" row itself is not dimmed

#### Scenario: Partly carried
- **GIVEN** the same player carrying 2 driftwood instead
- **WHEN** "Fogata" is highlighted
- **THEN** "2/3 Madera de la costa" is dimmed

#### Scenario: A new item recipe never displaces the fire
- **GIVEN** a solo player at the hut's workbench and a known workbench recipe named "Anzuelo" that sets no list order
- **WHEN** the list opens
- **THEN** "Fogata" is the first row and highlighted, and "Anzuelo" comes after "Trenzar trapos"

#### Scenario: Long rows
- **GIVEN** a row longer than the panel's 29 characters
- **WHEN** the list draws it
- **THEN** it ends in "…" and stays on one line

#### Scenario: A new recipe file
- **WHEN** a writer adds a workbench recipe `.tres`
- **THEN** the list shows it with no script change

#### Scenario: Solo, what can be made now
- **GIVEN** a solo player carrying one driftwood, one cloth and one dry grass
- **WHEN** the list opens
- **THEN** "Mechón" is the first row after the two ropes, and "Torcer soga" highlighted shows "Sale: 1 Soga"
