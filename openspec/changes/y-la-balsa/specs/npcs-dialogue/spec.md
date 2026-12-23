## ADDED Requirements

### Requirement: The clerk and his three windows
The clerk SHALL put a chain and a paper seal on the raft and unfold three windows, numbered one to three, on free dry cells a player can walk to, 5 to 9 steps from the raft and 5 tiles or more from one another (3 where the island has no more room), never on the raft's own ground, a way off, a post, a person, a find or anything standing. A player at a window SHALL ask for its stamp with a 1 s hold. The clerk walks to that window, puts on its cap and, if somebody living and standing is still within 2 tiles of it, answers them: when that window's turn has come he stamps, and says which comes next; when it has not, he says which it is waiting for. With nobody there he says so and waits. A window that has stamped is not asked again. Asked at several at once he goes first to the one whose turn it is, then to the others in the order they asked. The turns are always three, one, two. The third stamp SHALL let the raft go (door `cunos`) and leave him what he keeps ("The evidence"). A window takes nothing and asks for nothing. **Solo**, one player who has never met him walks to at most four windows, because every answer says where to go, and whoever remembers him to three. **With friends**, one can stand at each.

#### Scenario: Solo, the wrong window first
- **GIVEN** one offline player who asks at window one
- **WHEN** he gets there, and they then ask at three, at one and at two
- **THEN** he answers "Para este cuño falta el de la ventanilla tres. Vaya, que yo lo alcanzo.", then gives the three stamps, and the raft is free

#### Scenario: Solo walks off
- **GIVEN** one offline player who asked at a window and left before he got there
- **WHEN** he arrives
- **THEN** he gives no stamp, and the window can be asked again

#### Scenario: Three at three windows
- **GIVEN** three players, one standing at each window, who all ask at once
- **WHEN** he has gone to the three
- **THEN** he went to three, one and two, and the raft is free after three visits

### Requirement: The evidence
As he chains the raft, the clerk SHALL name what he will keep with the third stamp, and by no other door: of the fittings on the raft then, except the nailing and the padding, the one the run's number rolls highest; or two planks of its hull when it has none he can keep. With that stamp the fitting leaves the raft for good, with its bonus and its use, and what was in the box or on the stove is laid on the sand beside the raft first; the two planks cost the raft 35 of its integrity (data, what one mend gives), never taking it below 30, where it can still sail. The prompt at the last window SHALL say it too. With exactly 1 player, offline, the same.

#### Scenario: Solo loses the sail
- **GIVEN** one offline player whose raft carries a sail and nailing, and a clerk who named the sail
- **WHEN** he gives the third stamp
- **THEN** the raft has the nailing and no sail

#### Scenario: Solo, a full box
- **GIVEN** one offline player whose raft has a locker with 4 stacks in it, and a clerk who named the locker
- **WHEN** he gives the third stamp
- **THEN** the locker is gone and the 4 stacks lie beside the raft

#### Scenario: Solo, a bare raft
- **GIVEN** one offline player whose raft has no fittings, at 80 of 100
- **WHEN** the clerk states his terms, and later gives the third stamp
- **THEN** he had said "Son tres cuños. Con el tercero me quedo con dos palos, de evidencia.", and the raft is at 45

### Requirement: The chain
While the clerk holds the raft, a player at its launch point with a tool in hand that cuts metal or brush SHALL be able to cut the chain: 8 s with pliers, 10 s with a machete (data, as a tool's use of any lock). The prompt says what it costs: the tool breaks with the chain. The cut is heard 10 tiles around every 2 s, as forcing a lock is, and at the first noise the clerk protests from where he stands. When the hold completes the raft is free (door `cadena`), the tool in hand is gone, and nothing is taken from the raft. He calls nobody. A cut let go of begins again, and breaks nothing. Without such a tool in hand the prompt says which would do. With exactly 1 player, offline, the same.

#### Scenario: Solo with pliers
- **GIVEN** one offline player with pliers in hand at the chained raft
- **WHEN** they hold for 8 s
- **THEN** the raft is free with every fitting on it, and they have no pliers

#### Scenario: Solo thinks better of it
- **GIVEN** the same player 6 s into the hold
- **WHEN** they let go
- **THEN** the raft is still chained and the pliers are as they were

#### Scenario: Solo, bare hands
- **GIVEN** one offline player with nothing in hand at the chained raft
- **WHEN** they press to launch
- **THEN** nothing is cut, and they read "'Tá retenida: tres cuños, un alicate o paciencia."

### Requirement: The man who sells your raft
The seller SHALL stand beside the raft with a customer he is talking to, on free cells off the raft's own ground, and be spoken to by any player within 3 tiles, who then has his panel ("The seller's panel" of `ui-shell`). The raft SHALL be let go for goods worth 8 (data) by their trade value, which he counts in coconuts, to the half: four. It is paid in as many goes as it takes, by any player, each time with what they hold in hand: as many of that item as are still owed, or all they carry of it when that is less. He gives no change, and what he was given is not given back by any door. What has no trade value does not pay, nor does seawater (data). A mend or a fitting finished while he has the raft makes him glad and changes no price. The door is `pago`, or `parqueo` when he had been shown whose it is ("Proving it is yours"). With exactly 1 player, offline, that player pays alone.

#### Scenario: Solo pays
- **GIVEN** one offline player with 5 coconuts in hand, each worth 2
- **WHEN** they pick "Darle: Coco x4"
- **THEN** they have 1 coconut, the raft is free, the run is marked `balsa:venta:pago`, and the customer complains

#### Scenario: Solo, a bit of everything
- **GIVEN** one offline player with 3 ropes, each worth 1, and 3 coconuts
- **WHEN** they give the ropes, and then take the coconuts in hand
- **THEN** he says that two coconuts and a half are still owed, and the row offers 3 coconuts and says that he gives no change

#### Scenario: Solo mends it for him
- **GIVEN** one offline player who mends the raft once while the seller has it
- **WHEN** the mend is done
- **THEN** he says "¡Eso, arréglala! Así se vende mejor." and still asks for four coconuts

#### Scenario: Two pay at once
- **GIVEN** a host and a client who each pick to give 4 coconuts in the same moment
- **WHEN** the host's choice is taken first
- **THEN** only the host's coconuts are gone

### Requirement: Proving it is yours
A player who offers to prove that the raft is theirs SHALL be asked one question about the crossing it came on: what it ran into last, or how many times it ran into something ("What the raft ran into" of `crossing`), with three answers in an order dealt by the run's number, one of them right, and 20 s (data) to pick. The wrong ones are two other things a raft can run into, or two other numbers within 2 of the right one. A right answer SHALL bring his whole price down to 2 (data), one coconut for the parking, and nothing raises it again; if the party had already given him that much, by anybody, the raft is let go there and then. A wrong one, or none in time, adds 4 (data) to it, and the row that asks to be asked says so. He has two questions a run, one of each kind, in an order dealt by the run's number, and after a crossing with no hits only the second kind; once answered right, or with none left, he is not asked again. The one asked keeps the question if they close the panel, until its time is up; it is taken back, and does not count, if they go down, are caught or leave. He asks one player at a time, whoever that is and however they reached that beach. The host keeps the right answer and tells nobody which it is. **Solo**, the lone player was on that crossing. **With friends**, whoever is asked may be told by the rest. When nothing is known of that crossing (a run kept by an older version) he asks nothing.

#### Scenario: Solo remembers
- **GIVEN** one offline player whose raft was last hit by a rock
- **WHEN** they ask to be asked, and pick "Con una piedra"
- **THEN** he says the raft is theirs and asks one coconut for the parking

#### Scenario: Solo does not
- **GIVEN** the same player
- **WHEN** they pick "Con un tiburón"
- **THEN** he asks for six coconuts, 12, and one question is left

#### Scenario: Solo, a clean crossing
- **GIVEN** one offline player whose raft was not hit on the way
- **WHEN** they ask to be asked
- **THEN** the question is how many times it ran into something, "Ninguna" is among the answers, and there is no other after it

#### Scenario: Solo thinks too long
- **GIVEN** one offline player with the question before them
- **WHEN** 20 s pass
- **THEN** he says that it is not theirs, and asks for six coconuts

#### Scenario: One had paid, another knows
- **GIVEN** a client who has given the seller one coconut and a host who then answers right
- **WHEN** the answer is judged
- **THEN** the raft is let go with nothing more to pay

### Requirement: Untying it while he asks
While the seller waits for one player's answer, any other player SHALL be able to untie the raft at its launch point with an 8 s hold (data). When it completes the raft is free (door `soltada`), nothing is paid, the question is taken back, and his knots come off with the raft's own: it loses 25 of its integrity (data), never going below 30. The prompt says that it comes loose. The answer, the end of its time or the asked player's going away ends the hold, with nothing done. The player who is asked cannot untie, and while he asks nobody the raft's launch point only says that it is for sale. **Solo alternative:** one player alone cannot do both; knowing the answer gets them the parking price instead, and every other door is theirs.

#### Scenario: One talks, one unties
- **GIVEN** a raft at 80 of 100, a host with the question open and a client at the raft
- **WHEN** the client holds for 8 s before the host answers
- **THEN** the raft is free at 55 on both peers, the host's question closes, and the seller says he had already sold it twice

#### Scenario: The answer came too soon
- **GIVEN** the same two, the client 5 s into the hold
- **WHEN** the host answers wrong
- **THEN** the hold ends, the raft is still for sale, and the price is six coconuts

#### Scenario: Solo cannot be in two places
- **GIVEN** one offline player with the question open, standing at the raft
- **WHEN** they press at the raft
- **THEN** nothing is untied, and the question still waits

### Requirement: Ramón heard about the raft
Ramón SHALL have the raft among his news ("Word gets round"), with one line for each of three doors (`lines.md`): the three stamps, the cut chain and the full price paid. The other doors have none. With exactly 1 player, offline, the same.

#### Scenario: Solo, more legal than his boat
- **GIVEN** one offline player on island 3 who has met Ramón and then got the three stamps
- **WHEN** they talk to him again
- **THEN** he says "¿Con tres cuños? Entonces esa balsa 'tá más legal que mi bote.", and not a second time in that run
