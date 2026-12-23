class_name NetFailure
extends RefCounted
## net-platform "Failure reasons": why a host or join request failed. Enum holder only, because
## the NetManager autoload may declare no enum (core-services). Each reason's line, Spanish first
## with English beside, lives in game/resources/net_backends.tres; NONE and CANCELLED have none.

enum Reason {
	NONE,
	UNREACHABLE,
	TIMED_OUT,
	FULL,
	NOT_FOUND,
	CANCELLED,
	UNSUPPORTED,
	PLATFORM_UNAVAILABLE,
	NOT_SIGNED_IN,
	NO_PRIVILEGE,
	PORT_UNAVAILABLE,
	HOST_LEFT,
	INVALID_TARGET,
	## The two copies of the game have different version numbers (arguments: own, the host's).
	VERSION_DIFFERS,
	## The same number, but not the same game inside.
	BUILD_DIFFERS,
	## A name nobody knows on this network (typed instead of an IP).
	NAME_UNKNOWN,
	## The host was reached and then lost before the lobby or the run showed.
	JOIN_DROPPED,
	## Nobody answered at an address that only works inside another house than this one.
	HOME_ADDRESS,
	## Nobody answered at a public address (arguments: the port tried).
	NO_ANSWER_OUTSIDE,
	## toc-toc: the host's game never called this one back.
	NOBODY_CALLED,
}

## quien-toca: who knocked and could not come in, as the host reads it.
const KNOCK_VERSION: String = "Alguien quiso entrar con la versión %s y la tuya es la %s. Quien tenga el número más bajo tiene que bajar el juego nuevo."
const KNOCK_BUILD: String = "Alguien quiso entrar con otra copia de la misma versión. Instalen todos el mismo zip."
const KNOCK_FULL: String = "%s quiso entrar, pero ya son cuatro."


## The host's line for a `reason` and a `who` as NetManager.turned_away tells them.
static func turned_away_line(reason: Reason, who: String) -> String:
	match reason:
		Reason.VERSION_DIFFERS:
			return Habla.t(KNOCK_VERSION) % [who, NetVersion.version()]
		Reason.FULL:
			return Habla.t(KNOCK_FULL) % who
	return Habla.t(KNOCK_BUILD)
