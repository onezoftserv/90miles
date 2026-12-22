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
}
