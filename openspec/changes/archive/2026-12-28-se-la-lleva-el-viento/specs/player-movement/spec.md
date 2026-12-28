## ADDED Requirements

### Requirement: What is taken away under a hold
When the thing a player holds interact on is taken out of the world (a raft the hurricane breaks, a person who leaves), the hold SHALL end in that same tick and SHALL use nothing, also when it was about to be complete. The button still held, a new hold MAY start from 0 s on whatever is in reach then.

#### Scenario: Solo, the hurricane takes the raft from their hands
- **GIVEN** one offline player on the storm key with an untied raft, one hundredth of a second from the end of the launch hold
- **WHEN** the hurricane comes in and breaks the raft
- **THEN** no crossing starts, no error is written and the hold is over
