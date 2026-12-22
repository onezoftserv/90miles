## ADDED Requirements

### Requirement: A song on tape
A player who uses the keepsake *Casete de son* SHALL start the *son* on the host around themselves, whoever they are: the same song a Músico's 30 Sabor opens, with its listeners, its Ánimo, its call, its sound on every peer and its calm for the dogs. It spends no Sabor, gives no one a meter and draws no pips. It plays once a day for each holder and never over a song the holder already has playing; any other use that day only crackles. The songs above the son stay the Músico's. Solo alternative: with exactly 1 player, offline, the song's Ánimo lands on its holder.

#### Scenario: Solo, a Pescador's son
- **GIVEN** exactly one offline player, a Pescador at Ánimo 40 with the cassette
- **WHEN** they play it and 10 s pass
- **THEN** the son plays and their Ánimo is 42; used again later that day it plays nothing, and the next day it plays

#### Scenario: A client puts it on
- **GIVEN** a host and a client 2 tiles apart, neither a Músico
- **WHEN** the client plays the cassette
- **THEN** both peers hear the son and both players gain its Ánimo
