class_name NasaRow
extends Resource
## One row of the trap's bait table (la-nasa, FoodTuning.nasa_rows): what a bait brings by dawn.

## The bait item; empty: any other food.
@export var bait_id: StringName = &""
## What is in the trap at dawn.
@export var catch_id: StringName = &""
## How many, rolled evenly between the two.
@export var count_min: int = 1
@export var count_max: int = 1
## The odds that the night brings anything.
@export var chance: float = 1.0
