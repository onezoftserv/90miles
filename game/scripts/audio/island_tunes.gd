class_name IslandTunes
extends Resource
## la-vitrola: the tunes of one kind of island by day, a row of VitrolaTuning.

@export var family: DataEnums.ChainFamily = DataEnums.ChainFamily.SANDBAR
## Sound bank loops: the island's own first.
@export var tunes: Array[StringName] = []
