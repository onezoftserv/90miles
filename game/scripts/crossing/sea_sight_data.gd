class_name SeaSightData
extends Resource
## lo-que-pasa-flotando: one thing seen from a crossing, too far to touch (crossing "Things that float
## by"): the picture and the part of it that shows above the water, and what a rider says of it. One
## subresource each in res://resources/sea_sights.tres.

@export var id: StringName
@export var texture: Texture2D
## The part drawn, in the texture's pixels. Its last rows sit in the foam.
@export var region: Rect2
## What a rider says as it comes abreast, Spanish then English, in as many ways (LineWays: pairs, flattened).
@export var line: PackedStringArray
