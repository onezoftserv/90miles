## Why

Papo has played at four friends' houses. Each of those four games was handed his player id and his secret, whole. With the two, any of them can sit down at a fifth friend's party as Papo, take the body he left lying for 90 seconds, open his part of a trip kept for Saturday, and even cut him off while he is playing. The secret also travels in clear, so whoever reads the line has it too.

It is cheapest now, before v1 goes out: nobody outside has a kept trip or a player id to bring along. And v2 opens a second way in (Steam's invitations), where a party is no longer four people who pass an address by hand.

It is what anybody does with a signature: you sign in front of whoever asks, and they keep the paper, not your hand.

## What Changes

- **Each copy of the game gets a key of its own**, made the first time it opens. The game sends it to nobody (a phone's own backup takes it along with the rest: phone-play).
- **Whoever hosts asks a fresh question each time, and the friend's game signs it.** What a host keeps of a friend is no longer enough to be that friend anywhere else, nor there on another day.
- **Nobody loses anything on the day of the update.** Ids stay. A party's trip kept before it gives each friend their part back.
- **Whoever died and left has their part kept in their name too.** Until now, after the 90 seconds, that part went to anybody who said the id.
- **What a player notices:** nothing. No new button, window, text or step.
- **Solo:** no question and no signature.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `coop-networking`: MODIFIED "Player identity", "Reclaiming a player", "Join request", "Finishing a takeover", "Rematch with the same party" and "Coming back to the party's run"; ADDED "A party's run kept before the keys".
- `ui-shell`: MODIFIED "No name and no address in the report".

## Impact

- Changed: `game/scripts/net/player_identity.gd`, `identity_registry.gd`, `scripts/ui/game_settings.gd`, `fault_report.gd`, `scripts/run/party_save.gd` (a comment), `party_save_keeper.gd`, `scenes/net/coop_session.gd`, `scenes/shell/game_shell.gd`.
- Tests: new `test_la_firma_net.gd` and `test_la_firma_solo.gd`; the ones that spoke of the secret now speak of the key.
- Documents: `docs/v2/steam.md`, `docs/REFERENCE_DST.md`.
- A copy from before this change and one from after it do not play together, as with any change of the messages.
- Not here: one person with two computers, who goes on being two players until v2 can ask Steam for the account; a list of who was put out (v2, `sacar-del-grupo`).
