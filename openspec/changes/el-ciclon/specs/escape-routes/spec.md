## ADDED Requirements

### Requirement: The sea closed by the hurricane
On the storm key no route SHALL launch from the party's landing until the hurricane has passed: a launch, a hail or a boarding asked while the hurricane is warned or blowing is refused by the host with the reason that the sea is too rough ("La mar 'tá muy picá. Hasta que no pase el ciclón no sale na'."), spending nothing; once the trade wind comes in, routes launch as on any island. Every peer's prompt says so while it holds. With exactly 1 player, offline, the lone player's launch is refused and then allowed by the same rule.

#### Scenario: Solo cannot leave before the storm
- **GIVEN** one offline player on the storm key with a whole raft, 30 s after the landing
- **WHEN** they launch it
- **THEN** the launch is refused with the rough-sea line and the raft and its integrity are unchanged; after the hurricane has passed the same launch sails

### Requirement: Tying the raft down
On an island whose hurricane has not come in yet (the storm key, from the landing until the storm starts), a raft that is not tied down SHALL offer a job at its work point, "Amarrar la balsa": 2 rope and 3 s of work, fed and worked by anyone as a mend is. When the job is done the raft is tied, and it stays tied until it sails. When the hurricane comes in, a raft that is not tied down is smashed: it is gone with its fittings, and its locker's stacks, 2 driftwood and 1 rope lie where it stood; a tied raft loses the hurricane's damage to a tied raft (25) of its integrity, never below 5, and keeps everything else. The raft's site stays, so a raft can be built again there. The tie and the smash are host state that every client and a late joiner see. With exactly 1 player, offline, the lone player ties the raft down alone.

#### Scenario: Solo ties the raft down
- **GIVEN** one offline player on the storm key with 2 rope beside their raft at 70 integrity, the hurricane warned
- **WHEN** they choose "Amarrar la balsa" at the raft's work point, feed it the 2 rope and work it 3 s, and later the hurricane comes in
- **THEN** the raft is tied, the 2 rope are gone, and when the storm came in the raft lost 25 and stands at 45

#### Scenario: An untied raft is smashed
- **GIVEN** one offline player whose raft is not tied down when the hurricane comes in
- **WHEN** the storm comes in
- **THEN** the raft is gone, 2 driftwood and 1 rope lie where it stood, and the raft's site takes a new raft's parts

#### Scenario: No tie where no hurricane is coming
- **GIVEN** one offline player at a raft on a reef, and on the storm key after the hurricane has come in
- **WHEN** they open the raft's jobs
- **THEN** "Amarrar la balsa" is not among them
