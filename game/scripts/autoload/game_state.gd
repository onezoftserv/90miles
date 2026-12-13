extends Node
## GameState autoload (core-services spec): run-wide state, owned by the host.
## Run and party state arrive with their own changes; la-experiencia keeps the run's level here.

## Every content type, discovered from game/resources/.
var content: ContentCatalog = ContentCatalog.new()

## la-experiencia: the run's Experiencia level (the host's profile; a joiner hears it in the world
## state). 0 outside a run. Read through Experiencia.run_level().
var experiencia_level: int = 0


# el-ingles: the menus start in Spanish whatever the system's language is; the shell then applies
# the install's "Idioma" (Habla.set_locale).
func _ready() -> void:
	Habla.set_locale(Habla.locale)
