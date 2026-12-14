## ADDED Requirements

### Requirement: The tide takes the bar
When the last tide's last step comes, the host SHALL start the island's raft route for every player still on the island who could board (not dead, downed or in a last stand): no requirement is checked and nothing is spent, the refusal line under which a loose raft does not launch does not apply, no patrol's sight stops it and no boarding radius limits it; the raft's variant (under sail, in the Gulf Stream) leaves instead when one is discovered and holds for the first rider, as a launch from the raft picks; companions beside the raft board as on any launch. The raft's integrity, fittings and stove leave with it as on any launch, and every client hears the departure as on any launch. With no raft standing, nothing leaves, and the build site still takes work. With exactly 1 player, offline, the lone player leaves the same way.

#### Scenario: Solo leaves with the tide on a loose raft
- **GIVEN** a solo player on a final bar beside a raft at 10 integrity, which a launch would refuse
- **WHEN** the last step comes
- **THEN** the player has left by the raft route, the crossing that starts is the final crossing and the raft left at 10 integrity

#### Scenario: Nobody on the bar can leave without a raft
- **GIVEN** a solo player on a final bar whose build site was never finished
- **WHEN** the last step comes
- **THEN** nobody has left, the player swims on the flooded bar and the site still takes the raft's inputs

#### Scenario: Every player who can board leaves
- **GIVEN** a host and a client on a final bar, the client 20 tiles from the raft, the raft at 50 integrity
- **WHEN** the last step comes
- **THEN** both peers have left by the raft route on the host and on the client
