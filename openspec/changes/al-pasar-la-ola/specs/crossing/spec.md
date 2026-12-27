## ADDED Requirements

### Requirement: What waited for the wave
A call that "A swell about to land keeps the row" puts off SHALL count as made when the swell lands, whatever it asks for. Of several, what is said once SHALL be read first and then the one that hits soonest. What waited and asks for something SHALL NOT take the row from a danger called before that lands within its time and the 1.5 s after it; what is said once leaves that danger its last 1.5 s, as "A swell about to land keeps the row" says. One that hits soonest SHALL keep its own 3 s before a danger called after the swell takes the row. When each danger hits SHALL NOT change. Solo, offline, the same.

#### Scenario: Solo, a rock and a squall
- **GIVEN** one offline rider, loose, with a swell landing at 30 s, a rock 3 s after it and a squall 9.5 s after it, both called while the wave has the row
- **WHEN** the swell has landed and they held on
- **THEN** the row says which way to paddle until the rock is passed, and then to tie down

#### Scenario: Solo, a squall called just after
- **GIVEN** that rider with the rock 3 s after the swell and a squall called a moment after it landed
- **WHEN** the swell has landed and they held on
- **THEN** the row says which way to paddle until the rock is passed

#### Scenario: Solo, no wave about
- **GIVEN** the same rider with that rock and that squall and no swell
- **WHEN** each is called
- **THEN** each has the row from its own call on

### Requirement: A hole is told aboard
While the viewer swims, the row SHALL NOT tell of a hole that opens in their vessel. As they are back aboard it SHALL tell of it as of a new one, for its whole time, if there are more holes than they had been told of. One whose line had not had its time as they fell in SHALL count as untold. Solo, offline, the same.

#### Scenario: Solo, thrown in as it opens
- **GIVEN** one offline player in the water beside their raft
- **WHEN** a hole opens in it, and then they climb aboard
- **THEN** the row says to climb while they swim, and tells of the hole once they are aboard

#### Scenario: Solo, swept off by the wave it waited for
- **GIVEN** one offline player, loose, with a hole that opened a second before a swell lands
- **WHEN** the swell sweeps them off and they climb back
- **THEN** the row tells of the hole

### Requirement: Who was never seen is not missed
When an encounter drifts past untaken and this peer's row never told that it was there, the row SHALL say nothing of its going, unless it needed help or its going lowers the rider's Ánimo (the exception to "Encounters at sea" and "How an encounter ended waits its turn"). Solo, offline, the same.

#### Scenario: Solo, dolphins behind the squall
- **GIVEN** one offline rider whose row belongs to a squall and a rock all the while a pod swims by
- **WHEN** the pod is gone
- **THEN** no line says goodbye to it

#### Scenario: Solo, a castaway behind the squall
- **GIVEN** the same rider with a castaway in the place of the pod
- **WHEN** the castaway has fallen behind
- **THEN** the row says so, as the rider's Ánimo falls

### Requirement: The Strait's opening knows its sky
The first page of the final crossing's opening SHALL name a squall only when the crossing's plan has one still to come, before its end, as the page goes up. Each way, with the course held and without, SHALL have a page for either case, within two rows and in both languages. Where it names the last patrol, it SHALL say that it comes in any weather. When the squall keeps that patrol in port, the row SHALL say that it stays there in the time of the page that names it. Solo, offline, the same.

#### Scenario: Solo, with a motor
- **GIVEN** one offline rider on a raft with a motor, whose crossing ends before its squall would fall
- **WHEN** the Strait opens
- **THEN** the row names the current and the sharks and no squall

#### Scenario: Solo, put to sea in a squall
- **GIVEN** the same rider with a raft, who puts to sea as a squall falls
- **WHEN** it has hit and the opening can be read
- **THEN** the row names no squall

#### Scenario: Solo, under sail
- **GIVEN** the same rider with no motor
- **WHEN** the Strait opens
- **THEN** the row names the squall too, and its second page the last patrol, rain or shine

#### Scenario: Solo, the patrol in port
- **GIVEN** the same rider with a squall that leaves no room for the last patrol
- **WHEN** the Strait opens
- **THEN** no page names the patrol, and the row says that it does not come out in this weather
