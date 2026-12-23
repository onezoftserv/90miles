## Why

A co-op run can be left for another day (`seguir-juntos`), and the host keeps who had left it for good. When the run goes on, only the host remembers them. The friends who waited in the lobby were told of nobody, and nothing tells them later: their summary has no row for that friend, one joke fewer than the host's, and a landing can end in another way on each screen, because the ending where nobody is missing needs nobody lost. Seen on real games over the network (2026-12-22): the host read Yuni, Papo and Marta, and Papo read Yuni and Papo.

## What Changes

- As a kept run goes on, everybody in the lobby hears who had left it before, and why.

## Impact

- Specs: `coop-networking` "Removed player's cause".
- Code: `coop_session.gd` (`restore_removed`, and one function that takes the list, shared with `receive_lobby`).
- What a run keeps, who comes back and what a death means do not change. Exactly 1 player offline has nobody to tell.
