@tool
class_name LookSlot
extends Resource
## A slot for [LookItem].

## Selects which characters a fill chance applies to.
enum GenderMatch {
	FEMALE,
	MALE,
	## Applies when the character has no matching gender-specific chance.
	ANY,
}

## Display name.
@export var name: String

## Whether the slot is part of the character's permanent look.
##
## Permanent slots are always filled with an item and are excluded from look sets.
@export var permanent: bool

## Probability that the slot is filled when the look is randomized.
##
## Permanent slots are always filled.
## 0.0 never fills the slot.
## Empty dictionary defaults to 1.0.
@export var rand_chance: Dictionary[GenderMatch, float]

## Preview camera name in the scene at [member VisualMetadata.thumbnail_scene_path].
@export var thumbnail_camera: String

@export var conflicts: Array[LookSlot] = _create_empty_conflicts()


## Returns the fill chance for a character of [param gender].
func get_rand_chance(gender: Character.Gender) -> float:
	match gender:
		Character.Gender.FEMALE when rand_chance.has(GenderMatch.FEMALE):
			return rand_chance[GenderMatch.FEMALE]
		Character.Gender.MALE when rand_chance.has(GenderMatch.MALE):
			return rand_chance[GenderMatch.MALE]
		_:
			return rand_chance.get(GenderMatch.ANY, 1.0)


# Works around a Godot bug: using `= []` makes this script keep a default array
# that points back to the script through its LookSlot type, even when empty.
# This prevents Godot from freeing the script at exit. Creating the array here
# gives each instance its own array without storing it as the script's default.
static func _create_empty_conflicts() -> Array[LookSlot]:
	return []


func conflicts_with(other: LookSlot) -> bool:
	if not other:
		return false

	if other == self:
		return true

	return other in conflicts or self in other.conflicts
