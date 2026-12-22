# la-direccion-buena

## Why

A friend's first minute is spent on the join screen, and most ways it can go wrong said the same thing or nothing at all:

- Nobody at the address: 31 s of "Conectando…" (measured), then "No se pudo conectar.".
- "192.168.1" or "192.168.1.300": looked up as a name inside the frame, or the same 31 s.
- A copy of the game from another day: no check at all. The session's messages no longer match, so it stays on "Conectando…" or breaks once inside.
- The host closing while a friend is getting in: the run's "Se perdió la conexión" window over a run that never began.
- The host's lobby listed every address of the computer in alphabetical order, so a virtual machine's or a container's could come first, with nothing said about which one to give.

## What Changes

- Each failure has its own line on the join screen, with the address kept and "Conectar" focused: a badly written address (before anything connects), a name nobody knows, nobody there (10 s), another version (both numbers named), the same number with a different game inside, a full party, and a connection cut before getting in.
- Two copies compare their versions the moment their sockets meet, before any other message.
- A name is looked up without stopping the game. An IPv6 address can be typed.
- The host's lobby says "Para unirse: 192.168.1.70" with "Copiar"; the port goes with it when it is not 7777, and the other addresses follow under "Si no entran con esa". With no network it says so.
- A port already taken says what to do.

## Impact

- Specs: `net-platform`, `ui-shell`.
- Code: `NetVersion` (new), `NetManager`, `EnetBackend`, `NetPeers`, the join screen and the lobby. No outside service, no new autoload; solo opens no port and compares nothing.
