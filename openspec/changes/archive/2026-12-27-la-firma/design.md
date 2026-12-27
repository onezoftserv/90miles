## Context

- `PlayerIdentity` was an `id` (32 hex letters) and a `secret` (64), both in the settings file under `[player]`.
- `CoopSession._request_join()` sent name, id, secret and look: the first thing said after the versions agree. The host asked `IdentityRegistry.claim()`, which kept a SHA-256 of the secret and answered NEW, RECLAIM, TAKEOVER or GUEST.
- `PartySaveKeeper` writes one row for each player in `viaje-grupo.cfg`, with that hash. The shell hands them back with `remember_player()`, and the part is then given by id alone, because the id was checked before.
- The key inside a "Toc, toc" note (`HouseNote`) has nothing to do with any of this.

## Goals / Non-Goals

**Goals:** nothing that a host, or whoever reads the line, keeps from one evening makes them that friend on another; established cryptography that Godot already ships; no step more for the player; nobody loses their body, their part or their evening by the change.

**Non-Goals:** encrypting the session; telling the host that somebody is a guest; one person with two computers; accounts.

## Decisions

- **D1. ECDSA on the curve P-256 with SHA-256, by Godot's `Crypto` and `CryptoKey`** (Mbed TLS). Godot makes RSA keys in one call, but that took 54 to 978 ms on the machine this was written on, which would mean a thread and a state "my key is not ready" at the first launch. It has no call that makes a P-256 key, and reads one well. A key of that curve is a random number, so the game takes 32 bytes from `Crypto.generate_random_bytes` and writes them in the standard form (RFC 5915; the public half in RFC 5480). That form is all the game does by hand: making the public half, signing and checking are Godot's. Measured over 100: 0.36 ms to make, 0.34 to sign, 1.3 to check. Only `PlayerIdentity` knows the forms, and a test reads a published key (RFC 6979, A.2.5) and expects its published half.
- **D2. A number of the curve.** Not all 32 bytes are a key: the number has to be over zero and under the curve's order, which begins with `ffffffff`. `is_key` refuses all zeros and whatever begins like that. That leaves out every bad one and one good one in four thousand million, and asks Godot nothing, which would print an error. `create()` draws again until it is one.
- **D3. What is signed** is the SHA-256 of what it is for («90 Millas: quien entra en la partida») followed by the SHA-256 of the question, of the id and of the public half. Every piece has a fixed length, so no two sets of values give the same bytes. The host's own key is not in it: a host who wanted to pass a question on would only have to say the other host's, so it would protect nothing.
- **D4. Three messages**, all reliable, in `CoopSession`: `request_join(name, id, public_key, pinta)` from the friend, as before with the public half in place of the secret; `receive_question(question)` from the host, 32 fresh bytes; `answer_question(signature)` from the friend, once for each `request_join` it sends: a host who asked again in the middle of the run could be passing on what another host is asking at that moment. The questions are not in the versions' hello, which would save one turn of the line, because "Otra vez" has no hello and `NetManager` knows no session.
- **D5. The host, step by step.** `request_join` keeps the guards it had and one more, a question already out for that peer. With a good id and public half it keeps what it was asked with in `_asked` and asks; the 10 s start again. Without them the friend is a guest at once. A full party asks only an id it has already, whose player may be coming back; anybody else hears that it is full in that same call, as before, and is not left connected while the host picks "Otra vez", where they would run for a seat with the friends of the party. `answer_question` takes the question out, checks, and `_let_in` goes on where `request_join` used to: `claim()`, a full party, a takeover. A wrong signature is a guest, and neither side is told. `_asked` is cleared when the 10 s run out and when the friend goes.
- **D6. What could now happen while somebody is being asked.** The host may start the run: `run_begun` goes only to those in the list, and the one being asked hears it in `receive_lobby`, as any joiner. Told before, they would stand in a run without a body, and stay there if the party turned out to be full. They may pick a look: `request_pinta` keeps it.
- **D7. The registry keeps a proof**, the SHA-256 of the public half, where it kept the hash of the secret; the party's rows carry it as `proof`.
- **D8. Trips from before: the part is of the first friend who brings the id and signs.** Those rows have no `proof`. Leaving everybody a guest would lose their things. Whoever can know the id is a host they had played with, who had the secret too, so nothing gets worse; `_on_player_spawned` then writes the proof in the row. The file's format number stays at 1: nothing else in it changes, and no copy that players have reads the old field.
- **D9. The dead are remembered too.** `_on_player_leaving` called `remember_player` only for whoever leaves on their feet, so 90 s later a dead player's id was free and their part went by the id alone.
- **D10. An install from before keeps its id and makes a key**, which asks for its own save: `identity_stored` is true only when the file held both. A file whose key is spoiled gives a new id too: whoever knew that id by its key would not know it by another, and would take them for a guest every evening. If two windows opened at once on a file with no key, the first to save has it: `save()`, with the file held, looks again before it writes, and writes id and key whole. If the disk keeps nothing, the key would be another the next day, so for that evening they go to a friend's door as somebody new (`identity_at_a_door()`), the same one until the game closes, also if the disk recovers meanwhile, and what is theirs waits. The old secret stays in the file untouched and nobody reads it.
- **D11. Asked again at every "Otra vez".** The registry is born with each session. Remembering who proved what across it would save a few milliseconds and be one more thing to get wrong.
- **D12. Versions.** Two new messages change the stamp of the build, so a copy from before and one from after it tell each other that they are not the same version. No release has gone out without this change, so none can name one from before it (`build.py --meets`).

## References

- **Shattered Pixel Dungeon, Brogue CE and DCSS** are played alone, or on a server that keeps the accounts: there is no host to prove anything to, and nothing to borrow. (`reference/` was not on the machine where this was written.)
- **Don't Starve Together** (`docs/REFERENCE_DST.md`, "Crossplay and platform accounts" and "Server settings, admin and votes"; wiki "Dedicated Server"): a Klei account says who each player is, and servers keep lists by it. Borrowed: who you are does not belong to the server you play on. Rejected: a service of ours that vouches for people. It would have to be up for four friends to play in one house.

## Risks / Trade-offs

- **A host who passes the question on at that very moment still gets in** as the friend who is knocking at their door. Only then: a friend who is already in answers nothing. Accepted between friends who pass an address by hand; v2's way through Steam knows the account.
- **A past host can sit down first with your id** at a party that has not seen you, and there you play as a guest. Nothing of yours is lost.
- **65 bytes that are no point of the curve** make Godot print an error on the host. Only a copy somebody has altered sends them, and they get in as a guest.
- **A settings file copied to another computer** is the same player there, as before, if it was copied with its key. One copied before the key was made gives two keys to one id, and each kept trip then belongs to the computer that joined it first.
- **One more turn of the line** to come in.
- **Writing a key's form by hand** leans on what Godot 4.7.2 reads. The test with the published key would say so on the day of an update.
