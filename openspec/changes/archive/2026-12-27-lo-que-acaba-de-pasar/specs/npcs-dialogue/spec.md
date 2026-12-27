## ADDED Requirements

### Requirement: The smugglers begin with whoever has time
A crew of smugglers SHALL see nobody during the party's first seconds on an island (the file's `landing_s`, 6 s), so whoever lands at night reads where they are before anything is asked of them, and SHALL begin with nobody when less than the file's `dawn_s` (20 s) is left of their stay ashore: they put out unseen and may be met another night (whoever has heard their offer by then is waited for: "The smugglers wait for the answer"). A player who talks to them first SHALL still be answered. Solo the same.

#### Scenario: Solo, landing beside them
- **GIVEN** exactly one player, offline, who lands at night within sight of a crew on a robbery night
- **WHEN** 5 s pass
- **THEN** nobody has called and nothing is marked; a second later they call

#### Scenario: Solo, just before dawn
- **GIVEN** exactly one player, offline, who comes into their sight 10 s before dawn
- **WHEN** dawn breaks
- **THEN** they have hailed nobody, and no notice says that they left

### Requirement: A warning is for whoever is still there
The Comité's keeper SHALL call her warnings only to a player who stands in the post's light at that moment. For whoever has left it, the only thing said is that she let it go.

#### Scenario: Solo, out of the light in time
- **GIVEN** exactly one player, offline, seen in the light, who has been out of it for longer than the time to a warning
- **WHEN** she forgets them
- **THEN** the goat is the only line she has said since she saw them

### Requirement: Quiet while the guard is ashore
While a patrol boat has its people on the island, or rowing in or out, no companion SHALL call out news, an exchange, a pill or its hunger, and nobody ashore SHALL be shouted at by one. A hunger that came meanwhile SHALL be called out once the guard has gone, if it is still there. Whoever talks to a companion then SHALL hear, once a landing and before any news or small talk, one line of its state `guardia_en_tierra`, in Spanish and in English, that says to keep still; a companion who needs water, food or its pill says that first. Each of the ten companions SHALL have such a line. Solo the same.

#### Scenario: Solo, a squad on the beach
- **GIVEN** exactly one player, offline, with Papo beside them and news to tell, while a squad searches the island
- **WHEN** a minute passes, and then the player talks to him twice
- **THEN** he has called nothing out; the first talk is his line for the guard and the second is what he had to tell

#### Scenario: Solo, hungry at the wrong moment
- **GIVEN** exactly one player, offline, whose companion gets hungry while a squad is ashore
- **WHEN** the squad has rowed off
- **THEN** the companion calls out its hunger then, once

### Requirement: Whoever joins knows what they saw
From the moment a companion joins the party, the host SHALL take as hearsay every flag of the run that already held, and that companion SHALL NOT call such news out by itself: it tells them when somebody talks to it. The weather and the place are seen and not heard, and count as anybody's. For 20 s after somebody joined, and for 20 s after a person ashore was talked to, nobody SHALL call anything out. A companion that joins with the guard already ashore SHALL NOT take fright of that landing. What each took as hearsay SHALL come back with a saved run. Solo the same.

#### Scenario: Solo, a new friend and an old story
- **GIVEN** exactly one player, offline, who was caught by the coast guard on the second island
- **WHEN** Yusnavy joins them on the third
- **THEN** he never calls the capture out over his head, and speaks of it when the player talks to him

#### Scenario: Solo, one thing at a time
- **GIVEN** exactly one player, offline, with two companions who have news
- **WHEN** they have just talked to somebody ashore
- **THEN** nobody calls anything out for 20 s

### Requirement: A quarrel is heard from its first half
The rafters' quarrel ashore is written in rounds, and each round in pairs, a line and its answer, with one line more to end it. The answer SHALL come as soon as its line can have been read. When the next line would be an answer and more than two of the quarrel's pauses (7 s each) have gone by since the line before it, the quarrel SHALL go back to that line, at most once for the same line: the next time it goes on to the next pair. In every round alike. Solo the same.

#### Scenario: Solo, back an hour later
- **GIVEN** exactly one player, offline, who heard the first half of an exchange and walked away
- **WHEN** they come back after more than two turns
- **THEN** they hear the first half again, and then its answer

#### Scenario: Solo, past them for the third time
- **GIVEN** exactly one player, offline, who heard the same first half twice and walked away both times
- **WHEN** they come by again
- **THEN** they hear the first half of the next exchange, in the second round as in the first

### Requirement: Who already told you about her
Yamilé SHALL greet whoever has talked to Suset in this run and not to her as somebody she has heard of, and SHALL NOT introduce Suset to them. Solo the same.

#### Scenario: Solo, Suset first
- **GIVEN** exactly one player, offline, who has talked to Suset and never to Yamilé
- **WHEN** they talk to Yamilé
- **THEN** she says that Suset told her of them, and says her own name

## MODIFIED Requirements

### Requirement: He leaves at dusk
The boatman SHALL leave his island when dusk starts, or at once if it is already dusk or night, but never sooner than his file's minimum stay after he was stood, nor sooner than his file's talk stay (90 s) after a player met him for the first time: whoever has just heard what he needs has time to look for it, and is called to hurry even if he had already called. When the time left falls to his file's hurry time he calls once, shown over him on every peer. When he leaves, his body is removed on every peer, a notice says so in words that hold at any hour, to the players on the island and to nobody at sea, and he does not return on that island for the rest of the run. If he was given some parts but not enough, something for the trouble (his file's item) is left where he stood. Parts not handed over stay with the players. He leaves on the same clock for one player as for four.

#### Scenario: Solo runs out of time
- **GIVEN** one offline player who gave him 1 part, with 61 s to dusk and his minimum stay over
- **WHEN** 1 s passes, and then 60 more
- **THEN** he calls once to hurry at the first; after the rest he is gone, a rope lies where he stood and the tow flag is not set

#### Scenario: Solo, met as he was about to leave
- **GIVEN** one offline player who talks to him for the first time 4 s before he would leave, at night
- **WHEN** 30 s pass, and then 60 more
- **THEN** he calls to hurry at the first, and at the last he is gone

#### Scenario: Landing at dusk
- **GIVEN** the party lands on his island at night
- **WHEN** 149 s pass
- **THEN** he is still there; one second later he leaves
