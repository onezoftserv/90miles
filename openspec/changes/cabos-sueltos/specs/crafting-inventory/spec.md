## ADDED Requirements

### Requirement: The other four background recipes are taught
The run SHALL lay four found pages, one for each other background recipe: the clinic's prescription (suero casero) by the flotsam line from island 4, the teacher's notebook (agua de sereno) by the limestone cave from island 4, the songbook (maracas de coco) by the palm grove from island 4, and the reservist's manual (pala de campaña) by the empty raft from island 5, each also by a point every storm key has. Each teaches its recipe in a 2 s read and stays in the bag. Solo the same.

#### Scenario: A lone Pescador reads the songbook
- **GIVEN** one offline player who is the Pescador, carrying the songbook
- **WHEN** they read it
- **THEN** the notice row reads "Aprendiste: Maracas de coco", the bench lists the maracas, and the songbook is still in the bag

#### Scenario: A solo run lays all four
- **GIVEN** one offline player
- **WHEN** they reach the sandbar, the coast cay, the mangrove, the lighthouse key and then the storm key, or a reef with no cave
- **THEN** by island 5 each page has lain once, within 6 tiles of its point, where they can walk, on no island before its own
