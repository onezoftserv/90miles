## 1. The key

- [x] 1.1 `PlayerIdentity`: id and key, the public half, the proof, the question, the answer and its check
- [x] 1.2 `GameSettings`: the key kept, an install from before gains one and keeps its id, two windows at once end up with the same
- [x] 1.3 `FaultReport`: the key is never in the report

## 2. The question

- [x] 2.1 `IdentityRegistry` knows a player by their proof; one with no proof is of the first who answers
- [x] 2.2 `CoopSession`: `request_join`, `receive_question`, `answer_question`, `_let_in`; the 10 s; the run started while somebody is asked; the look picked meanwhile

## 3. The kept trip

- [x] 3.1 `PartySaveKeeper`: the proof in each row, written when an old row is taken; the dead who leave keep theirs
- [x] 3.2 `GameShell` hands the proofs back

## 4. Tests and trials

- [x] 4.1 `test_player_identity.gd`, `test_identity_registry.gd`, `test_la_firma_net.gd`, `test_la_firma_solo.gd` (exactly 1 player), and the ones that spoke of the secret
- [x] 4.2 A trip and settings written by the game before this change, opened with it
- [x] 4.3 Two real copies: in, cut, back in the same body
- [x] 4.4 `docs/v2/steam.md` and `docs/REFERENCE_DST.md` say how a player is known
