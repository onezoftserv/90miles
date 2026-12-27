## ADDED Requirements

### Requirement: Company aboard
On a crossing, whoever rides the player's own vessel and is no player, a companion or a man pulled out of the water, SHALL keep that player company as a teammate does: the company aura, measured from the middle of the deck and counted once however many ride. So the night takes no Ánimo for being alone, and no word beside Ánimo says that the player is. The same on every peer, and with exactly 1 player, offline.

#### Scenario: Solo, at night with Papo aboard
- **GIVEN** one offline player on a raft at night, with Papo aboard
- **WHEN** their Ánimo is reckoned
- **THEN** it does not fall for being alone, and rises as it does beside a friend

#### Scenario: Solo, with nobody aboard
- **GIVEN** one offline player on a raft at night, with nobody else
- **WHEN** their Ánimo is reckoned
- **THEN** it falls as on any night alone, and the word says so

#### Scenario: Somebody else's companion
- **GIVEN** a companion who boarded another crossing with another player
- **WHEN** this player's Ánimo is reckoned
- **THEN** that companion keeps them no company

#### Scenario: Solo, with Papo's flask empty
- **GIVEN** one offline player on a raft with Papo, whose flask is empty and ashore would sink their Ánimo
- **WHEN** their Ánimo is reckoned
- **THEN** he is only company, because his needs wait at sea
