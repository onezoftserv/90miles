## ADDED Requirements

### Requirement: What a press put in is said
When a player's press on a build site or a raft's job, or their choice in the raft's list, puts materials in, that player's notice row SHALL say what went in, in the recipe's order, with the sound of a thing set down: "Pusiste: Madera de la costa x4, Cámara x1, Soga x3". A heavy find that goes in from their hands is said the same way. In co-op the host tells only the player who pressed. Solo the same.

#### Scenario: Solo, at the raft's site
- **GIVEN** one offline player with 4 driftwood, 1 inner tube and 1 rope at the raft's empty site
- **WHEN** they press interact
- **THEN** the row reads "Pusiste: Madera de la costa x4, Cámara x1, Soga x1" ("Put in: Driftwood x4, Inner tube x1, Rope x1") and a thing set down is heard

#### Scenario: Solo, too much for one row
- **GIVEN** a press that puts in more kinds than the notice row can hold at the letters' size in use
- **WHEN** the line is drawn
- **THEN** it takes the short names of the objective row, and if that is still too long ends "y 2 más" ("and 2 more"), inside the row

#### Scenario: Only who pressed
- **GIVEN** a host and two clients at a raft's mend, the first client with a rope
- **WHEN** the first client presses
- **THEN** its row says the rope went in, and the host's and the other client's rows say nothing

### Requirement: A press with nothing it needs says so
When a player presses at a build site or a raft's job that has no work ready and nothing of theirs goes in, their notice row SHALL say "No traes na' de lo que falta." ("You have nothing it needs.") with the refuse sound. A press that goes on with work says nothing. In co-op only the player who pressed reads it. Solo the same.

#### Scenario: Solo, an empty bag
- **GIVEN** one offline player with an empty bag at the raft's site, which still lacks a tube
- **WHEN** they press interact
- **THEN** the row reads "No traes na' de lo que falta." and the refuse sound is heard

## MODIFIED Requirements

### Requirement: Build site prompt
A build site's prompt SHALL add lines from the site's state as this peer has it: while inputs are missing, one line per missing input or tag as "<Spanish name> x<count>", the first headed "Falta:", and ending "(traes N)" ("(you have N)") when the local player carries N of it, so they know a press puts it in, that end of the line whole on the next row when the prompt has no room for it; once every input is in, the shared build progress as a bar with a percentage. A staged build first adds the stage line, "Etapa 2/4: Armar el piso"; its "Falta:" lines name what that stage still needs and its bar shows that stage's own progress. While the local player has no energy for a build that costs energy (the work then goes on slowly), a line reads "Sin fuerzas: come algo." Deposited items, deposited tags and progress reach every peer, later joiners included, so every peer reads the same state. Solo the same.

#### Scenario: The raft site
- **GIVEN** a solo player next to the raft site holding 2 driftwood, with nothing deposited
- **WHEN** they press E
- **THEN** the lines under the prompt read "Etapa 1/4: Amarrar las cámaras", "Falta: Cámara x2" and "Soga x1"

#### Scenario: Solo, one of the two tubes
- **GIVEN** one offline player at the raft's site with nothing in it, carrying 1 inner tube and no rope
- **WHEN** they read the prompt
- **THEN** its lines read "Falta: Cámara x2 (traes 1)" and "Soga x1"; in English, "Needs: Inner tube x2 (you have 1)" and "Rope x1"

#### Scenario: Solo, the large letters
- **GIVEN** the letters set to large and one offline player carrying 12 driftwood at a site that lacks 4
- **WHEN** they read the prompt
- **THEN** "Falta: Madera de la costa x4" is one row and "(traes 12)" the next, whole

#### Scenario: A fire site on a client
- **GIVEN** a host and a client next to a fire site placed at the bench, with nothing deposited
- **WHEN** the host's player deposits 3 driftwood, then 1 dry grass, then works the site
- **THEN** the client's prompt reads "Falta: Madera de la costa x3" and "Yesca x1", then "Falta: Yesca x1" alone, then shows the bar rising

#### Scenario: Progress seen by a client
- **GIVEN** a host holding interact on a raft site with every input in and 45 of its 120 s of work done, and a client next to it
- **WHEN** the client draws the prompt
- **THEN** its lines read "Etapa 2/4: Armar el piso" and the bar at 50 %

#### Scenario: A joiner mid-build
- **GIVEN** a host who deposited everything into a fire site and worked it to 50 %
- **WHEN** a client joins and stands next to it
- **THEN** the client's prompt shows the bar at 50 % and no "Falta:" line

#### Scenario: Solo out of strength
- **GIVEN** a solo player at energy 0 next to a raft site with every input in
- **WHEN** the HUD is drawn
- **THEN** the lines under the prompt include "Sin fuerzas: come algo."

### Requirement: Raft work list
Pressing interact at a built raft's work with no job open (from any side of it, player-movement "A long thing answers along its length") SHALL open the raft's list where the crafting list opens: the raft's state line (and its fittings' lines in quiet gray when it has any) across both columns, then every known mend and fitting recipe by Spanish name, the mend first and highlighted while the raft is under its maximum, with carried/needed counts as on the workbench list; a heavy find that lies by the raft and would go in counts as carried. A row is dimmed when the player does not have all it needs, by the workbench list's rule, or when the raft cannot take it now (at its maximum, a fitting it has). Choosing a row the raft cannot take shows a Spanish reason and sends nothing. On a raft under 30 a row dimmed for its materials shows "Te faltan materiales." and sends nothing, but for the mend (escape-routes "A raft too loose to sail keeps her mend free"). Any other row, dimmed or not, starts that job, which then says what to bring. Solo the same.

#### Scenario: Solo opens the raft's list on the coast cay
- **GIVEN** a solo player at the work point of a beached raft at 48 of 100 with no fittings, carrying 4 nails, 1 driftwood and 1 rope
- **WHEN** they press E
- **THEN** the list's head reads "Balsa 48/100", the mend is its first row and highlighted, "Clavazón", "Defensas" and "Toldo" follow in that order, and with "Clavazón" highlighted it shows "4/4 Clavos"

#### Scenario: Solo, what can be done now stands out
- **GIVEN** a solo player at a beached raft at 48 of 100, carrying 1 driftwood, 1 rope and 3 nails
- **WHEN** they open the raft's list
- **THEN** "Remiendo" is lit and "Clavazón", which takes 4 nails, is dimmed; with a fourth nail it is lit too

#### Scenario: Solo, a dimmed row can still be laid
- **GIVEN** a solo player with nothing in the bag at the same raft
- **WHEN** they choose "Remiendo"
- **THEN** the mend lies on the raft and its prompt reads "Falta: Madera de la costa x1" and "Soga x1"

#### Scenario: A whole raft refuses a mend
- **GIVEN** a solo player at the work point of a raft at 100 of 100
- **WHEN** they choose "Remiendo"
- **THEN** "La balsa está entera." shows, nothing is sent and the list stays open

#### Scenario: A fitting it already has
- **GIVEN** a solo player at the work point of a raft with a toldo
- **WHEN** they choose "Toldo"
- **THEN** "La balsa ya lo tiene." shows, nothing is sent and the list stays open

#### Scenario: A client starts a mend
- **GIVEN** a host and a client, the client's player at the work point of a beached raft at 50 of 100
- **WHEN** the client chooses "Remiendo"
- **THEN** the host opens the mend on the raft and both peers show it

### Requirement: Raft jobs in the prompt
While a raft has an open job, the prompt of its work SHALL name the job and add the build-site lines (inventory-hud "Build site prompt"): a "Falta:" line for each missing input, then the shared progress bar. While the raft is under 30 integrity the line "La balsa no aguanta otro viaje: primero el remiendo." comes before them. Interact there deposits and works as at a build site. Every peer, joiners included, reads the same state. Solo the same.

#### Scenario: Solo mend missing its rope
- **GIVEN** a solo player at the raft's list who carries 1 driftwood and no rope
- **WHEN** they choose "Remiendo"
- **THEN** the driftwood is deposited, the prompt reads "[E] Trabajar en Remiendo" and its line reads "Falta: Soga x1"

#### Scenario: Solo, the reason stays while the mend lacks its rope
- **GIVEN** one offline player with nothing in the bag at a raft at 10 of 100 with a mend laid
- **WHEN** they read the prompt at any side of her
- **THEN** under "[E] Trabajar en Remiendo" it reads "La balsa no aguanta otro viaje: primero el remiendo.", then what is missing

#### Scenario: A joiner reads a half-done fitting
- **GIVEN** a host whose raft's toldo has every input in and half its work done
- **WHEN** a client joins and stands at the work point
- **THEN** the client's prompt shows the bar at 50 % and no "Falta:" line

### Requirement: A launch says what work it loses
While a raft that can launch has an unfinished job with work done on it, and the launch has the button (the player cannot take the job further, escape-routes "Raft work comes before the launch"), its launch prompt SHALL say that the work would be lost. It never refuses the launch. A job with only materials in it adds no line, because they come back. The same with exactly 1 player, offline.

#### Scenario: Solo, half a mend
- **GIVEN** one offline player whose raft at 48 of 100 has a mend half worked
- **WHEN** the lines of the launch's prompt are drawn
- **THEN** they include "El arreglo a medias se pierde."

### Requirement: A tap on work that is held says so
When the local player lets go of interact within 0.5 s of pressing it on something that takes a hold and would have accepted it, the HUD SHALL show the notice "Mantén [E] apretá." with the key or button in use. The same notice shows for a tap of the use button on an item whose use takes time. A press that finished, one held longer, one on a site still missing materials, and one on work that goes on by itself after a press (a fire, the raft's jobs) show nothing new, and once the player has held a press for that long no tap of theirs brings it again. When the same tap put materials in ("What a press put in is said"), this notice comes after that one instead of replacing it. Solo the same.

#### Scenario: Solo, a tap on a palm
- **GIVEN** one offline player at the foot of a palm with coconuts
- **WHEN** they tap interact for 0.2 s
- **THEN** the notice reads "Mantén [E] apretá."

#### Scenario: Solo, they already know
- **WHEN** the same player holds for a second and lets go, or holds until the coconut comes down
- **THEN** no such notice shows

#### Scenario: Solo, a fire
- **GIVEN** one offline player at a fire site with its wood and tinder in
- **WHEN** they tap interact
- **THEN** no such notice shows and the fire is built with the button up
