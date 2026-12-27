class_name AlbumRig
extends RefCounted
## una-a-la-vez: what a test of a first-sight line needs first: a clear picture, nothing over the player's
## head and every kind already in sight told, each for its whole time.


static func hush(album: AlbumKeeper) -> void:
	var fade := ScreenFade.over(album)
	if fade != null:
		fade.advance(fade.tuning.safety_s)
	for _turn: int in 40:
		var told: int = album.said.size()
		free_bubble(album)
		album.step(30.0)
		if album.said.size() == told:
			break
	free_bubble(album)
	album.said.clear()


static func free_bubble(album: AlbumKeeper) -> void:
	free_bubble_in(album.session)


## The same with no album: whatever `session`'s own player was saying is over.
static func free_bubble_in(session: CoopSession) -> void:
	var body := session.body(session.multiplayer.get_unique_id())
	var bubble: Node = body.get_node_or_null(NodePath(CoopSession.BUBBLE_NAME)) if body != null else null
	if bubble != null:
		bubble.free()
