# What is asked of the add-on

GodotSteam 4.24, the 4.x line, for `tools/build/steam_names.json`, the one list of `la-copia-de-steam`. Read on the add-on's open pages on 2026-12-23, never in its source nor in the add-on itself. **(?)** marks what is not certain. The number of arguments to compare is the full one, the optional ones included.

## `Steam`, by `SteamLink.steam()`

| Call | Answer | For |
| --- | --- | --- |
| `loggedOn()` | bool: a live line to Steam's servers | before hosting and joining |
| `getAppID()` | int | is a friend in this same game |
| `setGlobalConfigValueInt32(config: int, value: int)` | bool | 24 with 15000, 25 with 30000, in milliseconds |
| `initRelayNetworkAccess()` | nothing | once, at the start |
| `createLobby(lobby_type: int, max_members: int)` | nothing; `lobby_created`, or nothing at all | `createLobby(1, 5)`: 1 is friends and whoever is invited |
| `joinLobby(lobby_id: int)` | nothing; `lobby_joined` | |
| `leaveLobby(lobby_id: int)` | nothing | |
| `setLobbyData(lobby_id: int, key: String, value: String)` | bool. Owner only | the host's table |
| `getLobbyData(lobby_id: int, key: String)` | String, "" when missing | |
| `requestLobbyData(lobby_id: int)` | bool; `lobby_data_update` | a lobby one is not in |
| `getLobbyOwner(lobby_id: int)` | int, only from inside | |
| `getNumLobbyMembers(lobby_id: int)` | int, only from inside; 0 when not in it | before the next one, and to see that the lobby is lost |
| `getLobbyMemberByIndex(lobby_id: int, index: int)` | int | |
| `setLobbyMemberData(lobby_id: int, key: String, value: String)` | nothing. One's own only | the friend's `number` |
| `getLobbyMemberData(lobby_id: int, steam_id: int, key: String)` | String | |
| `inviteUserToLobby(lobby_id: int, steam_id: int)` | bool: sent, not received | the game's own list |
| `activateGameOverlayInviteDialog(lobby_id: int)` | nothing | Steam's window |
| `isOverlayEnabled()` | bool, false in the first seconds | at each press |
| `getFriendCount(friend_flags: int)` | int, -1 when not signed in | always with 0x04, real friends (?) |
| `getFriendByIndex(index: int, friend_flags: int)` | int | the same flags |
| `getFriendPersonaName(steam_id: int)` | String, "" or "[unknown]" when not known | |
| `getFriendGamePlayed(steam_id: int)` | Dictionary, empty when not playing: `id` (int), `lobby` (int, or a text when there is none (?)) | |
| `setPlayedWith(steam_id: int)` | nothing | |
| `getLaunchCommandLine()` | String | needs "Use launch command line" ticked on Valve's site: a step of `docs/release/steam.md` |
| `getConnectionRealTimeStatus(handle: int, lanes: int, get_status: bool)` | Dictionary: `["connection_status"]["ping"]` in ms | `lag_s`, with 0 lanes (?) and true |

| Signal | Arguments | Notes |
| --- | --- | --- |
| `lobby_created` | `connect: int, lobby_id: int` | `connect` 1 is good. Steam's 1 is good, Godot's 0 (`OK`) is good |
| `lobby_joined` | `lobby_id: int, permissions: int, locked: bool, response: int` | `response` 1 is good. It comes for the host's own lobby too |
| `lobby_data_update` | `success: bool, lobby_id: int, member_id: int` | `member_id == lobby_id`: the lobby's own data. `success` false: there is no such lobby |
| `lobby_chat_update` | `lobby_id: int, user_changed_id: int, making_change_id: int, chat_state: int` | bits: 1 came in; 2 left, 4 lost, 8 and 16 put out |
| `join_requested` | `lobby_id: int, friend_id: int` | an accepted invitation, or "Join game" |
| `new_launch_url_parameters` | none | read `getLaunchCommandLine()` again |
| `steam_server_connected` | none | the line to Steam's servers is back |
| `steam_shutdown` | none | |

## `SteamMultiplayerPeer`, by `ClassDB.instantiate(&"SteamMultiplayerPeer")`

| Call | Answer |
| --- | --- |
| `create_host(virtual_port: int)` | Error; called with 0. `ERR_ALREADY_IN_USE`, or `ERR_CANT_CREATE` when it cannot listen |
| `create_client(steam_id: int, virtual_port: int)` | Error; called with 0. It opens a listening place of its own too |
| `get_steam_id_for_peer_id(peer_id: int)` | int, 0 when unknown |
| `get_peer(peer_id: int)` | a `SteamPacketPeer`, or null |

Of that `SteamPacketPeer`: `get_connection_handle()` and `get_state()`, both int. States: 1 calling, 2 looking for a road, 3 connected, 4 closed by the other side, 5 broken on this side, 0 and below 0 no line.

The rest is Godot's own `MultiplayerPeer`: `close()`, `disconnect_peer(peer, force)`, `get_connection_status()`, `refuse_new_connections`, `peer_connected`, `peer_disconnected`.

## Never

`server_relay`, `no_delay`, `host_with_lobby()`, `connect_to_lobby()`, `add_peer()`, `setRichPresence("connect", ...)`, an app number given by us, `steam_appid.txt` in a copy that ships. A Steam id or a lobby is an int only inside the backend and a text everywhere else, and never goes through a float or JSON.
