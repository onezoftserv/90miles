## Why

Two copies of the game play together only when they come from the same commit. A copy already handed out can never be taught otherwise, so once v1 is out every fix to it, however small, would split its players for good. The rule has to be in v1 itself.

## What Changes

- The hello two copies exchange carries one more thing: the older releases this copy may meet. v1 names none.
- Two builds meet when they are the same one, as today, or when one names the other. The older one believes the newer one.
- A hello may be up to 4096 bytes long (256 until now), so a later release has room to say more.
- `build.py --meets 0.1.863` writes an older release into the one build that was tried with it. The source names none, so a name is never left behind by mistake.
- `check.py new.zip --with old.zip` plays a co-op run between two copies, each hosting once.
- **Solo:** nothing changes. Alone nothing is compared.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `net-platform`: MODIFIED "Versions meet before the session" and "A copy from the source meets its builds".

## Impact

`game/scripts/net/net_version.gd`, `tools/build/build.py`, `tools/build/check.py` and their tests. No message of the session changes, so the stamp is the same.
